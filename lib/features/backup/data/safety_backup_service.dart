import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:qe_edu/features/media/data/media_store.dart';

final safetyBackupProvider = Provider<SafetyBackupService>(
  (ref) => SafetyBackupService(
    ref.watch(dbProvider),
    ref.watch(clockProvider),
    media: ref.watch(mediaStoreProvider),
  ),
);

/// Copies of all study data, made right before an action that replaces or
/// deletes some of it (pack update, pack deletion, restore), so the learner
/// can go back (audit O-F1). The pictures and videos are not in the copies:
/// they stay in the media folder for as long as a copy refers to them.
class SafetyBackupService {
  SafetyBackupService(
    this._db,
    this._clock, {
    this.folder,
    this.tempDir,
    this.appDocDir,
    this.media,
  });

  /// How many copies are kept; the oldest go first.
  static const int keepN = 3;

  final QeDatabase _db;
  final Clock _clock;

  /// Test overrides; the app's own folders by default.
  final Directory? folder;
  final Directory? tempDir;
  final Directory? appDocDir;
  final MediaStore? media;

  /// In the app support folder: `app_flutter/` is part of the Android system
  /// backup, whose 25 MB limit these copies would use up.
  Future<String> _folderPath() async =>
      folder?.path ??
      p.join(
        (await getApplicationSupportDirectory()).path,
        MediaStore.safetyCopiesFolder,
      );

  /// Makes a copy and returns it. Returns null when that fails, for example on
  /// a full disk: the action the learner asked for still goes ahead, without
  /// an undo.
  Future<File?> create() async {
    String? archive;
    try {
      final service = BackupService(
        _db,
        _clock,
        tempDir: tempDir,
        media: media,
      );
      final folderPath = await _folderPath();
      archive = await service.createBackupArchive(withMedia: false);
      await service.saveBackupToFolder(archive, folderPath);
      await service.pruneOldest(folderPath, keepN);
      return File(p.join(folderPath, p.basename(archive)));
    } catch (e) {
      debugPrint('Safety copy failed: $e');
      return null;
    } finally {
      if (archive != null) {
        try {
          await File(archive).delete();
        } catch (_) {
          // Only the temporary original; the system clears that folder.
        }
      }
    }
  }

  /// The copies that exist, newest first.
  Future<List<BackupFileInfo>> list() async =>
      BackupService(_db, _clock).listBackupsInFolder(await _folderPath());

  /// Puts [copy] back. The app must be restarted afterwards, see [RestoreFlow].
  Future<bool> restore(File copy) => RestoreFlow.executeRestore(
    copy,
    _db,
    _clock,
    tempDir: tempDir,
    appDocDir: appDocDir,
    media: media,
  );
}
