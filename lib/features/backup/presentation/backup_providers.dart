import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';

/// The outcome of the last auto-backup, as recorded by
/// [BackupService.recordBackupResult].
class BackupStatus {
  const BackupStatus({this.lastOkAt, this.failedAt, this.error});

  final DateTime? lastOkAt;
  final DateTime? failedAt;
  final String? error;

  /// The most recent run failed (a later success clears this).
  bool get lastRunFailed =>
      failedAt != null && (lastOkAt == null || failedAt!.isAfter(lastOkAt!));
}

final backupStatusProvider = StreamProvider<BackupStatus>((ref) {
  final db = ref.watch(dbProvider);
  final query = db.select(db.appMeta)
    ..where(
      (t) => t.key.isIn(const [
        'backup_last_at',
        'backup_last_failed_at',
        'backup_last_error',
      ]),
    );
  return query.watch().map((rows) {
    final m = {for (final r in rows) r.key: r.value};
    DateTime? at(String key) {
      final ms = int.tryParse(m[key] ?? '');
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    }

    final error = m['backup_last_error'];
    return BackupStatus(
      lastOkAt: at('backup_last_at'),
      failedAt: at('backup_last_failed_at'),
      error: (error == null || error.isEmpty) ? null : error,
    );
  });
});

/// A folder outside the app for backups, see [BackupService.publicFolder].
final publicBackupFolderProvider = Provider<String?>(
  (ref) => BackupService.publicFolder,
);

/// The folder auto-backups go to: the user's pick, else the first default
/// that works on this phone.
final autoBackupFolderProvider = FutureProvider<String>((ref) async {
  ref.watch(settingsRevisionProvider);
  final picked = ref.watch(settingsServiceProvider).autoBackupFolder;
  return picked ??
      await BackupService.defaultAutoBackupFolder(
        publicFolder: ref.watch(publicBackupFolderProvider),
      );
});
