import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Audit F-17: auto-backup must not fail silently.
void main() {
  late Directory root;
  late QeDatabase db;
  late BackupService service;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('auto_backup_test');
    SharedPreferences.setMockInitialValues({});
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    service = BackupService(
      db,
      const SystemClock(),
      tempDir: await Directory(p.join(root.path, 'tmp')).create(),
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<String?> meta(String key) async => (await (db.select(
    db.appMeta,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  test(
    'the backup manifest records the installed app version (F-28)',
    () async {
      PackageInfo.setMockInitialValues(
        appName: 'QE Edu',
        packageName: 'com.qualityedify.qe_edu',
        version: '9.8.7',
        buildNumber: '42',
        buildSignature: '',
      );
      final zip = await service.createBackupArchive();
      final archive = ZipDecoder().decodeBytes(File(zip).readAsBytesSync());
      final manifest =
          jsonDecode(utf8.decode(archive.findFile('manifest.json')!.content))
              as Map<String, dynamic>;
      expect(manifest['appVersion'], '9.8.7+42');
    },
  );

  test('a successful run writes the archive and records it', () async {
    final folder = p.join(root.path, 'backups');
    final ok = await service.runAutoBackup(folder: folder, keepN: 5);

    expect(ok, isTrue);
    expect(
      Directory(folder).listSync().where((e) => e.path.endsWith('.qebackup')),
      hasLength(1),
    );
    expect(await meta('backup_last_status'), 'ok');
    expect(await meta('backup_last_at'), isNotNull);
  });

  test('backups leave no copies in the temporary folder (C-33)', () async {
    final temp = Directory(p.join(root.path, 'tmp'));
    final longAgo = DateTime.now().subtract(const Duration(days: 2));
    final shared = await File(p.join(temp.path, 'qe_1.qebackup')).create();
    await shared.setLastModified(longAgo);
    final sharedToday = await File(p.join(temp.path, 'qe_2.qebackup')).create();
    final notOurs = await File(p.join(temp.path, 'other.txt')).create();
    await notOurs.setLastModified(longAgo);

    await service.runAutoBackup(folder: p.join(root.path, 'b'), keepN: 5);

    expect(
      temp.listSync().map((e) => e.path),
      unorderedEquals([sharedToday.path, notOurs.path]),
    );
    expect(
      Directory(p.join(root.path, 'b')).listSync().single.path,
      endsWith('.qebackup'),
    );
  });

  test('a folder the app cannot write is recorded as a failure and retried '
      'next time', () async {
    // A path below a regular file can never be created.
    final blocker = File(p.join(root.path, 'blocker'))..writeAsStringSync('x');
    final ok = await service.runAutoBackup(
      folder: p.join(blocker.path, 'backups'),
      keepN: 5,
    );

    expect(ok, isFalse);
    expect(await meta('backup_last_status'), 'failed');
    expect(await meta('backup_last_error'), isNotEmpty);
    // Not marked as done, so the next app close tries again.
    expect(await meta('backup_last_at'), isNull);
  });

  test('isWritable tells a usable folder from an unusable one', () async {
    final blocker = File(p.join(root.path, 'blocker'))..writeAsStringSync('x');
    expect(await BackupService.isWritable(root.path), isTrue);
    expect(await BackupService.isWritable(p.join(blocker.path, 'x')), isFalse);
  });
}
