import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../core/db/qe_database.dart';
import '../../../core/utils/clock.dart';
import '../../media/data/media_file_copy.dart';
import '../../media/data/media_store.dart';
import '../../media/data/zip_entries.dart';
import 'backup_service.dart';

class RestoreException implements Exception {
  final String message;

  /// The live database was already closed, so nothing works until the app
  /// starts over. The data itself is as it was before.
  final bool needsRestart;

  RestoreException(this.message, {this.needsRestart = false});
  @override
  String toString() => message;
}

class RestoreFlow {
  /// Lets the learner pick a backup file; null when they cancel.
  static Future<File?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['qebackup'],
    );
    final path = result?.files.single.path;
    return path == null ? null : File(path);
  }

  /// The only files a backup contains (see BackupService), besides pictures and
  /// videos.
  static const _entries = {'manifest.json', 'data.db', 'settings.json'};

  /// Validates the whole backup first (manifest, database integrity and
  /// version, settings), and only then closes the live database and swaps
  /// the file in, rolling back on failure. Returns true on success; the
  /// caller must then restart the app's providers.
  ///
  /// [beforeSwap] runs once the backup is known to be good, while the live
  /// database is still open.
  static Future<bool> executeRestore(
    File backupFile,
    QeDatabase currentDb,
    Clock clock, {
    Directory? tempDir,
    Directory? appDocDir,
    SharedPreferences? prefs,
    MediaStore? media,
    Future<void> Function()? beforeSwap,
  }) async {
    tempDir ??= await getTemporaryDirectory();
    final restoreId = clock.now().millisecondsSinceEpoch;
    final workDir = Directory(p.join(tempDir.path, 'restore_$restoreId'));
    await workDir.create();

    media ??= MediaStore();
    Directory? incoming;
    final swapped = <File, File>{}; // live file -> its pre-restore copy
    Map<String, Object?>? oldSettings;
    var closed = false;
    try {
      // 1. Extract only the expected names; refuse any path (zip-slip).
      await _extract(backupFile.path, workDir.path);

      // 2. Manifest
      final manifestFile = File(p.join(workDir.path, 'manifest.json'));
      if (!await manifestFile.exists()) {
        throw RestoreException('Invalid backup format: Missing manifest.json');
      }
      final Map<String, dynamic> manifestData;
      try {
        manifestData =
            jsonDecode(await manifestFile.readAsString())
                as Map<String, dynamic>;
      } catch (_) {
        throw RestoreException('Invalid backup format: unreadable manifest');
      }
      if (manifestData['format'] != 1) {
        throw RestoreException(
          'Unsupported backup format version: ${manifestData['format']}',
        );
      }
      final backupSchema = manifestData['schemaVersion'];
      if (backupSchema is! int) {
        throw RestoreException('Invalid backup format: Missing schemaVersion');
      }
      if (backupSchema > currentDb.schemaVersion) {
        throw _newerBackup();
      }

      // 3. The database itself, before anything live is touched.
      final extractedDbFile = File(p.join(workDir.path, 'data.db'));
      if (!await extractedDbFile.exists()) {
        throw RestoreException('Invalid backup format: Missing data.db');
      }
      _checkDatabase(extractedDbFile.path, currentDb.schemaVersion);

      // 4. Settings, parsed up front.
      Map<String, dynamic>? settingsData;
      final settingsFile = File(p.join(workDir.path, 'settings.json'));
      if (await settingsFile.exists()) {
        try {
          settingsData =
              jsonDecode(await settingsFile.readAsString())
                  as Map<String, dynamic>;
        } catch (_) {
          throw RestoreException('Invalid backup format: unreadable settings');
        }
      }

      // Their names come from their content, so these files replace nothing.
      // Should the restore fail after all, the next clean-up deletes them.
      final names = manifestData['media'];
      if (names is List && names.isNotEmpty) {
        incoming = await media.openIncoming();
        await _extractMedia(
          backupFile.path,
          names.whereType<String>().toSet(),
          (await media.folder()).path,
          incoming.path,
        );
        await media.adopt(incoming);
      }

      await beforeSwap?.call();

      // 5. Swap. The WAL and shared-memory files go with the old database:
      // left behind, SQLite would replay them onto the restored one.
      appDocDir ??= await getApplicationDocumentsDirectory();
      final liveDb = File(p.join(appDocDir.path, qeDatabaseFileName));
      closed = true;
      await currentDb.close();
      for (final suffix in const ['', '-wal', '-shm']) {
        final f = File('${liveDb.path}$suffix');
        if (await f.exists()) {
          swapped[f] = await f.rename('${f.path}.pre_restore');
        }
      }
      await extractedDbFile.copy(liveDb.path);

      if (settingsData != null) {
        prefs ??= await SharedPreferences.getInstance();
        oldSettings = {for (final key in prefs.getKeys()) key: prefs.get(key)};
        await _replaceSettings(prefs, settingsData);
      }

      // The restore is done. The old files are no longer a way back: one that
      // can't be deleted must not undo it.
      final leftovers = swapped.values.toList();
      swapped.clear();
      for (final old in leftovers) {
        await _tryDelete(old);
      }
      return true;
    } catch (e) {
      // Roll back a partial swap.
      if (swapped.isNotEmpty) {
        final restored = swapped.keys.first;
        if (await restored.exists()) await restored.delete();
        for (final entry in swapped.entries) {
          await entry.value.rename(entry.key.path);
        }
      }
      if (oldSettings != null) {
        try {
          await _replaceSettings(prefs!, oldSettings);
        } catch (e) {
          debugPrint('Putting the settings back failed: $e');
        }
      }
      if (e is RestoreException) rethrow;
      throw RestoreException('Restore failed: $e', needsRestart: closed);
    } finally {
      if (incoming != null) await media.discard(incoming);
      await _tryDelete(workDir);
    }
  }

  static Future<void> _tryDelete(FileSystemEntity entity) async {
    try {
      await entity.delete(recursive: true);
    } on FileSystemException catch (e) {
      debugPrint('Deleting ${entity.path} failed: $e');
    }
  }

  static Future<void> _replaceSettings(
    SharedPreferences prefs,
    Map<String, Object?> settings,
  ) async {
    await prefs.clear();
    for (final MapEntry(:key, value: val) in settings.entries) {
      if (val is String) {
        await prefs.setString(key, val);
      } else if (val is int) {
        await prefs.setInt(key, val);
      } else if (val is double) {
        await prefs.setDouble(key, val);
      } else if (val is bool) {
        await prefs.setBool(key, val);
      } else if (val is List) {
        await prefs.setStringList(key, val.map((e) => e.toString()).toList());
      }
    }
  }

  /// Unpacks the study data and settings of [backup] to [folder].
  static Future<void> _extract(String backup, String folder) => Isolate.run(() {
    final input = InputFileStream(backup);
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input);
      } catch (_) {
        throw RestoreException('Invalid backup: not a backup archive');
      }
      if (archive.isEmpty) {
        throw RestoreException('Invalid backup: not a backup archive');
      }
      for (final file in archive) {
        if (!file.isFile) continue;
        final name = file.name;
        if (p.isAbsolute(name) ||
            p.split(p.normalize(name)).contains('..') ||
            name.contains('\\')) {
          throw RestoreException('Invalid backup: unexpected file "$name"');
        }
        if (!_entries.contains(name)) continue;
        final out = File(p.join(folder, name)).openSync(mode: FileMode.write);
        try {
          zipBlocks(file).forEach(out.writeFromSync);
        } finally {
          out.closeSync();
        }
      }
    } finally {
      input.closeSync();
    }
  });

  /// Copies the pictures and videos [names] that aren't in [have] to [folder]:
  /// from [backup], or from beside it, where automatic backups keep them. One
  /// that is missing or damaged is left out, because the study data is worth
  /// restoring without it.
  static Future<void> _extractMedia(
    String backup,
    Set<String> names,
    String have,
    String folder,
  ) => Isolate.run(() {
    final input = InputFileStream(backup);
    try {
      final inside = {
        for (final file in ZipDecoder().decodeStream(input))
          if (file.isFile) file.name: file,
      };
      for (final name in names) {
        if (!MediaStore.fileName.hasMatch(name)) continue;
        if (File(p.join(have, name)).existsSync()) continue;
        final entry = inside['${BackupService.mediaFolder}/$name'];
        final beside = File(
          p.join(p.dirname(backup), BackupService.mediaFolder, name),
        );
        try {
          final copy = copyMedia(
            entry != null ? zipBlocks(entry) : fileBlocks(beside),
            Directory(folder),
          );
          if (copy.file != name) File(p.join(folder, copy.file)).deleteSync();
        } on MediaException {
          continue;
        } on FormatException {
          continue;
        } on PathNotFoundException {
          continue;
        }
      }
    } finally {
      input.closeSync();
    }
  });

  static RestoreException _newerBackup() => RestoreException(
    'This backup was created with a newer version of the app. '
    'Please update the app before restoring.',
  );

  /// Opens [path] read-only and requires a sound file whose schema version
  /// this app can open (it migrates older ones up on first open).
  static void _checkDatabase(String path, int currentSchema) {
    final Database db;
    try {
      db = sqlite3.open(path, mode: OpenMode.readOnly);
    } catch (_) {
      throw RestoreException('Invalid backup: the database cannot be opened');
    }
    try {
      final String integrity;
      final int version;
      try {
        integrity = db
            .select('PRAGMA integrity_check')
            .first
            .values
            .first
            .toString();
        version = db.select('PRAGMA user_version').first.values.first as int;
      } catch (_) {
        throw RestoreException('Invalid backup: the database is damaged');
      }
      if (integrity != 'ok') {
        throw RestoreException('Invalid backup: the database is damaged');
      }
      if (version < 1) {
        throw RestoreException('Invalid backup: not a qeEdu database');
      }
      if (version > currentSchema) throw _newerBackup();
    } finally {
      db.dispose();
    }
  }
}
