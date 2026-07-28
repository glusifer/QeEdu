import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';

void main() {
  group('isAutoBackupDue (gate)', () {
    test('false when disabled', () {
      expect(
        BackupService.isAutoBackupDue(
          enabled: false,
          folder: '/backups',
          lastBackupAtMs: null,
          nowMs: 1000,
        ),
        isFalse,
      );
    });

    test('false when folder unset', () {
      expect(
        BackupService.isAutoBackupDue(
          enabled: true,
          folder: null,
          lastBackupAtMs: null,
          nowMs: 1000,
        ),
        isFalse,
      );
      expect(
        BackupService.isAutoBackupDue(
          enabled: true,
          folder: '',
          lastBackupAtMs: null,
          nowMs: 1000,
        ),
        isFalse,
      );
    });

    test('true when enabled, folder set, and never backed up before', () {
      expect(
        BackupService.isAutoBackupDue(
          enabled: true,
          folder: '/backups',
          lastBackupAtMs: null,
          nowMs: 1000,
        ),
        isTrue,
      );
    });

    test('false when last backup was under 24h ago', () {
      final now = DateTime(2026, 1, 2).millisecondsSinceEpoch;
      final lastBackup = DateTime(2026, 1, 1, 12).millisecondsSinceEpoch;
      expect(
        BackupService.isAutoBackupDue(
          enabled: true,
          folder: '/backups',
          lastBackupAtMs: lastBackup,
          nowMs: now,
        ),
        isFalse,
      );
    });

    test('true when last backup was over 24h ago', () {
      final now = DateTime(2026, 1, 3).millisecondsSinceEpoch;
      final lastBackup = DateTime(2026, 1, 1).millisecondsSinceEpoch;
      expect(
        BackupService.isAutoBackupDue(
          enabled: true,
          folder: '/backups',
          lastBackupAtMs: lastBackup,
          nowMs: now,
        ),
        isTrue,
      );
    });
  });

  group('selectFilesToPrune', () {
    BackupFileInfo fakeBackup(int i) {
      return BackupFileInfo(
        file: File.fromUri(Uri.file('backup_$i.qebackup')),
        modified: DateTime(2026, 1, 1).add(Duration(days: -i)),
        bytes: 100,
      );
    }

    test('returns empty when count <= keepN', () {
      final backups = List.generate(3, fakeBackup);
      expect(BackupService.selectFilesToPrune(backups, 5), isEmpty);
      expect(BackupService.selectFilesToPrune(backups, 3), isEmpty);
    });

    test('returns everything beyond keepN, newest kept', () {
      final backups = List.generate(7, fakeBackup); // index 0 = newest
      final pruned = BackupService.selectFilesToPrune(backups, 5);
      expect(pruned.length, 2);
      expect(pruned, [backups[5], backups[6]]);
    });

    test('negative keepN prunes nothing (defensive)', () {
      final backups = List.generate(3, fakeBackup);
      expect(BackupService.selectFilesToPrune(backups, -1), isEmpty);
    });
  });
}
