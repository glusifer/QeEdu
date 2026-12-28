import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' as drift;
import 'package:file_picker/file_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/db/qe_database.dart';
import '../../../core/utils/clock.dart';

/// A `.qebackup` file discovered in the auto-backup folder.
class BackupFileInfo {
  final File file;
  final DateTime modified;
  final int bytes;

  const BackupFileInfo({
    required this.file,
    required this.modified,
    required this.bytes,
  });
}

class BackupService {
  final QeDatabase _db;
  final Clock _clock;

  /// Work folder for building archives; the system temp folder by default.
  final Directory? tempDir;

  BackupService(this._db, this._clock, {this.tempDir});

  /// The installed version, e.g. `1.0.0+1` (audit F-28: it was hard-coded).
  static Future<String> _appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (_) {
      return 'unknown';
    }
  }

  /// Where auto-backups go unless the user picked a folder that passed
  /// [isWritable]: the app's own external files folder, which needs no
  /// permission on any Android version (scoped storage makes most picked
  /// folders unwritable through `dart:io`).
  static Future<String> defaultAutoBackupFolder() async {
    final base = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : null;
    return p.join(
      (base ?? await getApplicationDocumentsDirectory()).path,
      'Backups',
    );
  }

  /// True when the app can create [folderPath] and write a file in it.
  static Future<bool> isWritable(String folderPath) async {
    try {
      final dir = await Directory(folderPath).create(recursive: true);
      final probe = File(p.join(dir.path, '.qeedu_write_test'));
      await probe.writeAsString('ok');
      await probe.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Creates a backup in [folder] and prunes it to [keepN]. The outcome is
  /// recorded in app_meta (`backup_last_status`, `backup_last_error`) for
  /// Settings to show; only a success moves `backup_last_at`, so a failed
  /// run is retried at the next app close (audit F-17).
  Future<bool> runAutoBackup({
    required String folder,
    required int keepN,
  }) async {
    try {
      final zipPath = await createBackupArchive();
      try {
        await saveBackupToFolder(zipPath, folder);
      } finally {
        await File(zipPath).delete();
      }
      await pruneOldest(folder, keepN);
      await recordBackupResult(ok: true);
      return true;
    } catch (e) {
      await recordBackupResult(ok: false, error: e.toString());
      return false;
    }
  }

  Future<void> recordBackupResult({required bool ok, String? error}) async {
    await _db.transaction(() async {
      Future<void> put(String key, String value) => _db
          .into(_db.appMeta)
          .insertOnConflictUpdate(
            AppMetaCompanion(key: drift.Value(key), value: drift.Value(value)),
          );
      await put('backup_last_status', ok ? 'ok' : 'failed');
      await put('backup_last_error', error ?? '');
      if (ok) {
        await put(
          'backup_last_at',
          _clock.now().millisecondsSinceEpoch.toString(),
        );
      } else {
        await put(
          'backup_last_failed_at',
          _clock.now().millisecondsSinceEpoch.toString(),
        );
      }
    });
  }

  /// Pure gate: should an auto-backup run right now?
  /// Exposed static so it can be tested without a filesystem or DB.
  static bool isAutoBackupDue({
    required bool enabled,
    required String? folder,
    required int? lastBackupAtMs,
    required int nowMs,
    Duration minInterval = const Duration(hours: 24),
  }) {
    if (!enabled) return false;
    if (folder == null || folder.isEmpty) return false;
    if (lastBackupAtMs == null) return true;
    return nowMs - lastBackupAtMs > minInterval.inMilliseconds;
  }

  /// Pure prune selection: given backups newest-first, returns the ones
  /// beyond [keepN] that should be deleted.
  static List<BackupFileInfo> selectFilesToPrune(
    List<BackupFileInfo> backupsNewestFirst,
    int keepN,
  ) {
    if (keepN < 0 || backupsNewestFirst.length <= keepN) return const [];
    return backupsNewestFirst.sublist(keepN);
  }

  /// Copies an existing backup archive into a persistent folder
  /// (as opposed to [saveBackup], which shares/prompts for a one-off save).
  Future<void> saveBackupToFolder(String zipPath, String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final dest = p.join(folderPath, p.basename(zipPath));
    // Under its real name only once complete: half a copy would count as the
    // newest backup, and push out a good one.
    final part = await File(zipPath).copy('$dest.part');
    await part.rename(dest);
  }

  /// Lists `.qebackup` files in [folderPath], newest first.
  Future<List<BackupFileInfo>> listBackupsInFolder(String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) return [];

    final entities = await dir.list().toList();
    final infos = <BackupFileInfo>[];
    for (final entity in entities) {
      if (entity is File && entity.path.endsWith('.qebackup')) {
        final stat = await entity.stat();
        infos.add(
          BackupFileInfo(
            file: entity,
            modified: stat.modified,
            bytes: stat.size,
          ),
        );
      }
    }
    infos.sort((a, b) => b.modified.compareTo(a.modified));
    return infos;
  }

  /// Deletes backups in [folderPath] beyond the newest [keepN].
  Future<void> pruneOldest(String folderPath, int keepN) async {
    final backups = await listBackupsInFolder(folderPath);
    final toDelete = selectFilesToPrune(backups, keepN);
    for (final b in toDelete) {
      await b.file.delete();
    }
  }

  /// Deletes what earlier backups left in the temporary folder: archives that
  /// were shared (the receiving app may read them for a while, so nothing
  /// knows when to delete them) and work folders of interrupted runs. Each is
  /// as large as all study data (audit C-33).
  Future<void> _deleteLeftovers(Directory tempDir) async {
    final yesterday = _clock.now().subtract(const Duration(days: 1));
    final ours = RegExp(r'^(qe_\d+\.qebackup|(backup|restore)_\d+)$');
    await for (final entry in tempDir.list()) {
      if (!ours.hasMatch(p.basename(entry.path))) continue;
      try {
        if ((await entry.stat()).modified.isBefore(yesterday)) {
          await entry.delete(recursive: true);
        }
      } on FileSystemException {
        // Android clears this folder too, when space runs low.
      }
    }
  }

  /// Creates a .qebackup ZIP in a temporary directory and returns the path.
  Future<String> createBackupArchive() async {
    final tempDir = this.tempDir ?? await getTemporaryDirectory();
    await _deleteLeftovers(tempDir);
    final backupId = _clock.now().millisecondsSinceEpoch;
    final workDir = Directory(p.join(tempDir.path, 'backup_$backupId'));
    await workDir.create();

    try {
      // 1. Vacuum DB into workDir (atomic snapshot)
      final dbPath = p.join(workDir.path, 'data.db');
      await _db.customStatement('VACUUM INTO ?', [dbPath]);

      // 2. Export settings
      final prefs = await SharedPreferences.getInstance();
      final prefsMap = <String, dynamic>{};
      for (final key in prefs.getKeys()) {
        prefsMap[key] = prefs.get(key);
      }
      final settingsFile = File(p.join(workDir.path, 'settings.json'));
      await settingsFile.writeAsString(jsonEncode(prefsMap));

      // 3. Manifest
      final manifest = {
        'format': 1,
        'appVersion': await _appVersion(),
        'schemaVersion': _db.schemaVersion,
        'createdAt': _clock.now().toIso8601String(),
      };
      final manifestFile = File(p.join(workDir.path, 'manifest.json'));
      await manifestFile.writeAsString(jsonEncode(manifest));

      // 4. Zip it up
      final zipPath = p.join(tempDir.path, 'qe_$backupId.qebackup');
      final encoder = ZipFileEncoder();
      encoder.create(zipPath);
      await encoder.addFile(File(dbPath));
      await encoder.addFile(settingsFile);
      await encoder.addFile(manifestFile);
      await encoder.close();
      return zipPath;
    } finally {
      if (await workDir.exists()) {
        await workDir.delete(recursive: true);
      }
    }
  }

  /// Prompts the user to save/share the backup file.
  Future<void> saveBackup(String zipPath) async {
    if (Platform.isAndroid || Platform.isIOS) {
      // ignore: deprecated_member_use
      await Share.shareXFiles([
        XFile(zipPath, mimeType: 'application/zip'),
      ], subject: 'QE Edu Backup');
    } else {
      final outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Backup',
        fileName: p.basename(zipPath),
        type: FileType.custom,
        allowedExtensions: ['qebackup'],
      );
      if (outputFile != null) {
        await File(zipPath).copy(outputFile);
      }
    }
  }
}
