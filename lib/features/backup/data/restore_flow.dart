import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../core/db/qe_database.dart';
import '../../../core/utils/clock.dart';

class RestoreException implements Exception {
  final String message;
  RestoreException(this.message);
  @override
  String toString() => message;
}

class RestoreFlow {
  /// Prompts the user to pick a backup file and attempts to restore it.
  /// Throws [RestoreException] if validation fails.
  /// Needs the current [QeDatabase] to check schema versions and close it.
  static Future<bool> pickAndRestore(
    QeDatabase currentDb,
    Clock clock, {
    Future<void> Function()? beforeSwap,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['qebackup'],
    );

    if (result == null || result.files.single.path == null) {
      return false; // User canceled
    }

    final backupFile = File(result.files.single.path!);
    return await executeRestore(
      backupFile,
      currentDb,
      clock,
      beforeSwap: beforeSwap,
    );
  }

  /// The only files a backup contains (see BackupService).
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
    Future<void> Function()? beforeSwap,
  }) async {
    tempDir ??= await getTemporaryDirectory();
    final restoreId = clock.now().millisecondsSinceEpoch;
    final workDir = Directory(p.join(tempDir.path, 'restore_$restoreId'));
    await workDir.create();

    final swapped = <File, File>{}; // live file -> its pre-restore copy
    try {
      // 1. Extract only the expected names; refuse any path (zip-slip).
      final Archive archive;
      try {
        archive = ZipDecoder().decodeBytes(await backupFile.readAsBytes());
      } catch (_) {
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
        await File(
          p.join(workDir.path, name),
        ).writeAsBytes(file.content as List<int>);
      }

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

      await beforeSwap?.call();

      // 5. Swap. The WAL and shared-memory files go with the old database:
      // left behind, SQLite would replay them onto the restored one.
      appDocDir ??= await getApplicationDocumentsDirectory();
      final liveDb = File(p.join(appDocDir.path, qeDatabaseFileName));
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
        await prefs.clear();
        for (final entry in settingsData.entries) {
          final val = entry.value;
          if (val is String) {
            await prefs.setString(entry.key, val);
          } else if (val is int) {
            await prefs.setInt(entry.key, val);
          } else if (val is double) {
            await prefs.setDouble(entry.key, val);
          } else if (val is bool) {
            await prefs.setBool(entry.key, val);
          } else if (val is List) {
            await prefs.setStringList(
              entry.key,
              val.map((e) => e.toString()).toList(),
            );
          }
        }
      }

      for (final old in swapped.values) {
        await old.delete();
      }
      swapped.clear();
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
      if (e is RestoreException) rethrow;
      throw RestoreException('Restore failed: $e');
    } finally {
      if (await workDir.exists()) {
        await workDir.delete(recursive: true);
      }
    }
  }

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
