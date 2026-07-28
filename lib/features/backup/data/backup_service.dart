import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' as drift;
import 'package:file_picker/file_picker.dart';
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

  BackupService(this._db, this._clock);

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
    await File(zipPath).copy(dest);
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

  /// Creates a .qebackup ZIP in a temporary directory and returns the path.
  Future<String> createBackupArchive() async {
    final tempDir = await getTemporaryDirectory();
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
        'appVersion': '1.1.0',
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

      // Update last backup timestamp
      await _db
          .into(_db.appMeta)
          .insertOnConflictUpdate(
            AppMetaCompanion(
              key: const drift.Value('backup_last_at'),
              value: drift.Value(
                _clock.now().millisecondsSinceEpoch.toString(),
              ),
            ),
          );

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
