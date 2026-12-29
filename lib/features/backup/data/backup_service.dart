import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' as drift;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../../core/db/qe_database.dart';
import '../../../core/utils/clock.dart';
import '../../media/data/media_store.dart';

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

  /// The pictures and videos to back up.
  final MediaStore media;

  BackupService(this._db, this._clock, {this.tempDir, MediaStore? media})
    : media = media ?? MediaStore();

  /// The installed version, e.g. `1.0.0+1` (audit F-28: it was hard-coded).
  static Future<String> _appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (_) {
      return 'unknown';
    }
  }

  /// The folder other apps and a computer can read, and that stays when the
  /// app is uninstalled. Android 11 and later let an app create its own files
  /// here without a permission. Null outside Android.
  static final String? publicFolder = Platform.isAndroid
      ? '/storage/emulated/0/Download/QeEdu'
      : null;

  /// Where auto-backups go unless the user picked a folder that passed
  /// [isWritable]: the first of these that takes a file.
  /// 1. The app's own external files folder. It needs no permission, but some
  ///    Android builds fail to create it.
  /// 2. [publicFolder].
  /// 3. The app's private documents, which nothing outside the app can read.
  static Future<String> defaultAutoBackupFolder({String? publicFolder}) async {
    final external = await _externalFilesFolder();
    for (final folder in [
      if (external != null) p.join(external, _backupsFolder),
      ?publicFolder,
    ]) {
      if (await isWritable(folder)) return folder;
    }
    return p.join(
      (await getApplicationDocumentsDirectory()).path,
      _backupsFolder,
    );
  }

  static const _backupsFolder = 'Backups';

  static Future<String?> _externalFilesFolder() async {
    try {
      return (await getExternalStorageDirectory())?.path;
    } catch (_) {
      return null; // Not Android, or the phone can't provide it.
    }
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
      final zipPath = await createBackupArchive(withMedia: false);
      try {
        await _saveMediaBeside(zipPath, folder);
        await saveBackupToFolder(zipPath, folder);
      } finally {
        await File(zipPath).delete();
      }
      await pruneOldest(folder, keepN);
      await _pruneMedia(folder);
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
  /// (as opposed to [shareBackup], which hands it to another app).
  Future<void> saveBackupToFolder(
    String zipPath,
    String folderPath, {
    String? name,
  }) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final dest = p.join(folderPath, name ?? p.basename(zipPath));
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

  /// The names of automatic backups, see [createBackupArchive].
  static final _automaticName = RegExp(r'^qe_\d+\.qebackup$');

  /// Deletes automatic backups in [folderPath] beyond the newest [keepN].
  /// Backups saved by hand ([saveToPhone]) can be in the same folder and stay.
  Future<void> pruneOldest(String folderPath, int keepN) async {
    final backups = [
      for (final backup in await listBackupsInFolder(folderPath))
        if (_automaticName.hasMatch(p.basename(backup.file.path))) backup,
    ];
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

  /// The folder next to automatic backups that holds their pictures and videos,
  /// once for all of them: the files never change, and a copy in every backup
  /// would fill the phone.
  static const mediaFolder = 'media';

  /// Marks the pictures and videos beside the backups in [folder] as not meant
  /// for the phone's gallery, which would show hundreds of them. A folder
  /// where the learner keeps files of their own is left as it is.
  static Future<void> keepOutOfGallery(String folder) async {
    final dir = Directory(p.join(folder, mediaFolder));
    final marker = File(p.join(dir.path, '.nomedia'));
    try {
      if (!await dir.exists() || await marker.exists()) return;
      await for (final file in dir.list()) {
        if (!_isOurs(file)) return;
      }
      await marker.create();
    } on FileSystemException {
      // A full gallery is no reason to go without a backup.
    }
  }

  static String _mediaName(FileSystemEntity file) =>
      p.basename(file.path).replaceFirst(RegExp(r'\.part$'), '');

  static bool _isOurs(FileSystemEntity file) =>
      MediaStore.fileName.hasMatch(_mediaName(file));

  Future<void> _saveMediaBeside(String zipPath, String folder) async {
    final names = await MediaStore.mediaOfBackup(File(zipPath));
    if (names.isEmpty) return;
    final from = await media.folder();
    final to = Directory(p.join(folder, mediaFolder));
    await to.create(recursive: true);
    await keepOutOfGallery(folder);
    for (final name in names) {
      final source = File(p.join(from.path, name));
      final dest = File(p.join(to.path, name));
      if (await dest.exists() || !await source.exists()) continue;
      final part = await source.copy('${dest.path}.part');
      await part.rename(dest.path);
    }
  }

  /// Deletes the pictures and videos that no backup left in [folder] needs.
  Future<void> _pruneMedia(String folder) async {
    final dir = Directory(p.join(folder, mediaFolder));
    if (!await dir.exists()) return;
    final Set<String> needed;
    try {
      needed = await MediaStore.mediaOfBackups(Directory(folder));
    } catch (_) {
      return; // An unreadable backup may need any of them.
    }
    await for (final file in dir.list()) {
      // The learner picks this folder, so it can hold files of their own.
      if (_isOurs(file) && !needed.contains(_mediaName(file))) {
        await file.delete();
      }
    }
  }

  /// The pictures and videos in the database copy at [path].
  static List<String> _mediaIn(String path) {
    final db = sqlite.sqlite3.open(path, mode: sqlite.OpenMode.readOnly);
    try {
      return [
        for (final row in db.select(MediaStore.usedFilesSql))
          row['file'] as String,
      ];
    } finally {
      db.dispose();
    }
  }

  /// Creates a .qebackup ZIP in a temporary directory and returns the path.
  /// It always lists the pictures and videos it belongs to. It also contains
  /// them, unless they stay available elsewhere ([withMedia] is false).
  Future<String> createBackupArchive({bool withMedia = true}) async {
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
      final mediaFiles = await Isolate.run(() => _mediaIn(dbPath));
      final manifest = {
        'format': 1,
        'appVersion': await _appVersion(),
        'schemaVersion': _db.schemaVersion,
        'createdAt': _clock.now().toIso8601String(),
        'media': mediaFiles,
      };
      final manifestFile = File(p.join(workDir.path, 'manifest.json'));
      await manifestFile.writeAsString(jsonEncode(manifest));

      // 4. Zip it up
      final zipPath = p.join(tempDir.path, 'qe_$backupId.qebackup');
      await _zip(
        zipPath,
        [dbPath, settingsFile.path, manifestFile.path],
        withMedia && mediaFiles.isNotEmpty
            ? [
                for (final name in mediaFiles)
                  p.join((await media.folder()).path, name),
              ]
            : const [],
      );
      return zipPath;
    } finally {
      if (await workDir.exists()) {
        await workDir.delete(recursive: true);
      }
    }
  }

  /// In the background: videos take long enough to make the app hang.
  static Future<void> _zip(
    String zipPath,
    List<String> files,
    List<String> mediaFiles,
  ) => Isolate.run(() async {
    final encoder = ZipFileEncoder()..create(zipPath);
    for (final path in files) {
      await encoder.addFile(File(path));
    }
    for (final path in mediaFiles) {
      if (!File(path).existsSync()) continue;
      // They are compressed already, and the encoder keeps what it compresses
      // in memory.
      encoder.addArchiveFile(
        ArchiveFile.stream(
          '$mediaFolder/${p.basename(path)}',
          InputFileStream(path),
        )..compression = CompressionType.none,
      );
    }
    await encoder.close();
  });

  /// Saves the backup file in [folder] under a name that tells its date.
  Future<void> saveToPhone(String zipPath, String folder) {
    final now = _clock.now().toIso8601String();
    final stamp = now
        .split('.')
        .first
        .replaceAll(':', '-')
        .replaceAll('T', '_');
    return saveBackupToFolder(
      zipPath,
      folder,
      name: 'qeedu_backup_$stamp.qebackup',
    );
  }

  /// Hands the backup file to another app. False when the user closed the
  /// share sheet without choosing one.
  Future<bool> shareBackup(String zipPath) async {
    // ignore: deprecated_member_use
    final result = await Share.shareXFiles([
      XFile(zipPath, mimeType: 'application/zip'),
    ], subject: 'QE Edu Backup');
    return result.status != ShareResultStatus.dismissed;
  }
}
