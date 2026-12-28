import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/media_files.dart';
import '../../support/study_db.dart';

/// A backup must bring the pictures and videos back on another phone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late SharedPreferences prefs;
  late QeDatabase db;
  late MediaStore store;
  late BackupService service;

  Directory dir(String name) =>
      Directory(p.join(root.path, name))..createSync(recursive: true);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('media_backup_test');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = memoryDb();
    store = MediaStore(root: dir('old'), safetyCopies: dir('safety'));
    service = BackupService(
      db,
      const SystemClock(),
      tempDir: dir('tmp'),
      media: store,
    );
    await seedPack(db);
    final own = OwnMediaRepository(db, store);
    await own.add(1, File('test/fixtures/media/crack.png'));
    await own.add(1, File('test/fixtures/media/welding.mp4'));
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  List<String> namesIn(Directory folder) =>
      [for (final e in folder.listSync()) p.basename(e.path)]..sort();

  /// Restores [backup] on a phone that has nothing yet, and returns the media
  /// folder there.
  Future<Directory> restoreElsewhere(File backup) async {
    final phone = MediaStore(root: dir('new'), safetyCopies: dir('safety2'));
    final empty = QeDatabase.forTesting(NativeDatabase.memory());
    await RestoreFlow.executeRestore(
      backup,
      empty,
      const SystemClock(),
      tempDir: dir('tmp2'),
      appDocDir: dir('docs2'),
      prefs: prefs,
      media: phone,
    );
    final restored = QeDatabase.forTesting(
      NativeDatabase(File(p.join(root.path, 'docs2', qeDatabaseFileName))),
    );
    await phone.collectGarbage(restored);
    await restored.close();
    return phone.folder();
  }

  test('a backup contains the files', () async {
    final backup = File(await service.createBackupArchive());
    final folder = await restoreElsewhere(backup);
    expect(namesIn(folder), namesIn(await store.folder()));
    expect(
      File(
        p.join(folder.path, namesIn(folder).firstWhere((n) => n.endsWith('4'))),
      ).readAsBytesSync(),
      fixture('welding.mp4'),
    );
  });

  test('automatic backups keep each file once, beside them', () async {
    final folder = dir('auto');
    expect(await service.runAutoBackup(folder: folder.path, keepN: 1), isTrue);
    final backup = folder.listSync().whereType<File>().single;
    final size = backup.lengthSync();
    final beside = Directory(p.join(folder.path, BackupService.mediaFolder));
    expect(namesIn(beside), namesIn(await store.folder()));
    // The video isn't in there.
    final full = File(await service.createBackupArchive()).lengthSync();
    expect(size, lessThan(full - fixture('welding.mp4').length));

    final restored = await restoreElsewhere(backup);
    expect(namesIn(restored), namesIn(beside));
  });

  test('files that no automatic backup needs any more go away', () async {
    final folder = dir('auto');
    await service.runAutoBackup(folder: folder.path, keepN: 1);
    final beside = Directory(p.join(folder.path, BackupService.mediaFolder));
    // The learner chose this folder and may keep things there.
    File(p.join(beside.path, 'holiday.jpg')).writeAsStringSync('x');

    await db.delete(db.attachments).go();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await service.runAutoBackup(folder: folder.path, keepN: 1);
    expect(namesIn(beside), ['holiday.jpg']);
  });

  test('a restore goes ahead without a file that is gone', () async {
    final folder = dir('auto');
    await service.runAutoBackup(folder: folder.path, keepN: 1);
    final beside = Directory(p.join(folder.path, BackupService.mediaFolder));
    final video = beside.listSync().firstWhere((e) => e.path.endsWith('mp4'));
    video.deleteSync();
    final restored = await restoreElsewhere(
      folder.listSync().whereType<File>().single,
    );
    expect(namesIn(restored).single, endsWith('.png'));
  });
}
