import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/data/pack_reader.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/diff_service.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/media_files.dart';
import '../../support/study_db.dart';

/// Pictures and videos that come with a pack.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late QeDatabase db;
  late MediaStore store;
  late PackReader reader;
  late ImportRepository repository;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('pack_media_test');
    SharedPreferences.setMockInitialValues({});
    db = memoryDb();
    store = MediaStore(
      root: root,
      safetyCopies: Directory(p.join(root.path, 'safety')),
    );
    reader = PackReader(db, store);
    repository = ImportRepository(db, const SystemClock(), store);
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  File zip(Map<String, List<int>> entries) => zipWith(root, 'p.zip', entries);

  Future<void> import(PackToImport read) =>
      repository.writeNewPack(read.pack, media: read.media);

  Future<Map<String, List<MediaItem>>> installed() async => {
    for (final q in await db.select(db.questions).get())
      q.questionUid: MediaItem.decodeList(q.mediaJson),
  };

  /// What the media folder holds.
  Future<List<String>> stored() async =>
      [for (final e in (await store.folder()).listSync()) p.basename(e.path)]
        ..sort();

  List<String> codes(PackToImport read) => [
    for (final f in read.pack.findings) f.code.code,
  ];

  test(
    'a zip brings pictures, animations and videos to its questions',
    () async {
      final read = await reader.readFile(
        zip({
          'my pack/questions.csv': utf8.encode(
            mediaCsv([
              // By path with other capitals, by bare name with a space, two in
              // one cell, and the Windows way.
              r'q1,One,Images/CRACK.png,,',
              r'q2,Two,weld bead.gif; images\crack.png,,',
              r'q3,Three,,clips/welding.mp4,images/crack.png',
              r'q4,Four,,,',
            ]),
          ),
          'my pack/images/crack.png': fixture('crack.png'),
          'my pack/images/weld bead.gif': fixture('welding.gif'),
          'my pack/clips/welding.mp4': fixture('welding.mp4'),
          'my pack/images/unused.png': fixture('sideways.jpg'),
          '__MACOSX/my pack/._questions.csv': [0],
        }).path,
      );
      expect(codes(read), isEmpty);
      await import(read);

      final media = await installed();
      final crack = media['q1']!.single;
      expect(
        (crack.width, crack.height, crack.kind),
        (480, 300, MediaKind.image),
      );
      expect(media['q2']!.map((m) => m.file!.split('.').last), ['gif', 'png']);
      expect(media['q2']!.last.file, crack.file);
      expect(
        [for (final m in media['q3']!) (m.kind, m.place)],
        [
          (MediaKind.video, MediaPlace.question),
          (MediaKind.image, MediaPlace.explanation),
        ],
      );
      expect(media['q4'], isEmpty);
      // The picture that no question names stays out, and so does the work
      // folder.
      expect(await stored(), hasLength(3));
    },
  );

  test('every file that will be missing is reported, with its row', () async {
    final read = await reader.readFile(
      zip({
        'questions.csv': utf8.encode(
          mediaCsv([
            'q1,One,crak.png,,',
            'q2,Two,drawing.svg,,',
            'q3,Three,https://example.com/a.png,,',
            'q4,Four,broken.png,,',
          ]),
        ),
        'drawing.svg': utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"/>'),
        'broken.png': fixture('crack.png').take(20).toList(),
      }).path,
    );
    expect(read.pack.hasErrors, isFalse);
    expect(
      [for (final f in read.pack.findings) '$f'],
      unorderedEquals([
        allOf(contains('W-106'), contains('Row 7'), contains('crak.png')),
        allOf(contains('W-108'), contains('Row 8'), contains('supported')),
        allOf(contains('W-109'), contains('Row 9')),
        allOf(contains('W-108'), contains('Row 10'), contains('damaged')),
      ]),
    );
    await import(read);
    expect((await installed())['q1']!.single.file, isNull);
  });

  test('a zip needs exactly one CSV', () async {
    final csv = utf8.encode(mediaCsv(['q1,One,,,']));
    final none = await reader.readFile(
      zip({'crack.png': fixture('crack.png')}).path,
    );
    expect(codes(none), ['E-023']);
    final two = await reader.readFile(zip({'a.csv': csv, 'b.csv': csv}).path);
    expect(codes(two), ['E-023']);
    expect(await stored(), isEmpty);
  });

  test('a path out of the pack is an error', () async {
    for (final path in ['../a.png', '/etc/a.png', r'C:\a.png']) {
      final read = await reader.readText(mediaCsv(['q1,One,$path,,']));
      expect(codes(read), ['E-019'], reason: path);
    }
  });

  test('pictures for the explanation need qe-csv/3', () async {
    final read = await reader.readText(
      mediaCsv(['q1,One,,,a.png'], schema: '2'),
    );
    // Reported as an unknown column, as an older app would.
    expect(codes(read), ['W-003']);
    expect(read.pack.questions.single.media, isEmpty);
  });

  group('an update', () {
    late String crackFile;

    setUp(() async {
      await import(
        await reader.readFile(
          zip({
            'q.csv': utf8.encode(mediaCsv(['q1,One,a.png,,', 'q2,Two,,,'])),
            'a.png': fixture('crack.png'),
          }).path,
        ),
      );
      crackFile = (await installed())['q1']!.single.file!;
    });

    test('with only the CSV keeps the pictures', () async {
      final read = await reader.readText(
        mediaCsv(['q1,One again,a.png,,', 'q2,Two,,,'], version: 2),
      );
      expect(codes(read), isEmpty);
      await import(read);
      await store.collectGarbage(db);
      expect((await installed())['q1']!.single.file, crackFile);
      expect(await stored(), [crackFile]);
    });

    test('notices a new picture under the old name', () async {
      final read = await reader.readFile(
        zip({
          'q.csv': utf8.encode(
            mediaCsv(['q1,One,a.png,,', 'q2,Two,,,'], version: 2),
          ),
          'a.png': fixture('sideways.jpg'),
        }).path,
      );
      final staging = await _preview(db, read);
      expect((staging.updateCount, staging.unchangedCount), (1, 1));
      await import(read);
      await store.collectGarbage(db);
      expect(await stored(), [(await installed())['q1']!.single.file]);
      expect(await stored(), isNot([crackFile]));
    });

    test('leaves the pictures the learner added', () async {
      final own = OwnMediaRepository(db, store);
      final q1 = (await db.select(db.questions).get()).first.id;
      await own.add(q1, File('test/fixtures/media/welding.gif'));
      await import(await reader.readText(mediaCsv(['q1,Changed,,,'])));
      await store.collectGarbage(db);
      final media = (await own.watchAll().first)[q1]!.single.item;
      expect(await stored(), [media.file]);
      expect((media.width, media.height), (480, 300));
    });

    test('that is undone needs the old pictures, so they stay', () async {
      final safety = SafetyBackupService(
        db,
        const SystemClock(),
        folder: store.safetyCopies,
        tempDir: await Directory(p.join(root.path, 'tmp')).create(),
        media: store,
      );
      final copy = await safety.create();
      await db.delete(db.packs).go();
      await store.collectGarbage(db);
      expect(await stored(), [crackFile]);

      await copy!.delete();
      await store.collectGarbage(db);
      expect(await stored(), isEmpty);
    });
  });

  test(
    'a cancelled import leaves no files, an open one is left alone',
    () async {
      final read = await reader.readFile(
        zip({
          'q.csv': utf8.encode(mediaCsv(['q1,One,a.png,,'])),
          'a.png': fixture('crack.png'),
        }).path,
      );
      await store.collectGarbage(db);
      expect(read.media!.existsSync(), isTrue);
      await store.discard(read.media!);
      expect(await stored(), isEmpty);

      // The app was closed during an import: the next start cleans up.
      await store.openIncoming();
      await MediaStore(
        root: root,
        safetyCopies: store.safetyCopies,
      ).collectGarbage(db);
      expect(await stored(), isEmpty);
    },
  );

  test('nothing is deleted while a safety copy cannot be read', () async {
    final folder = await store.folder();
    File(p.join(folder.path, '${'a' * 64}.png')).writeAsStringSync('x');
    store.safetyCopies!.createSync();
    final bad = File(p.join(store.safetyCopies!.path, 'qe_1.qebackup'))
      ..writeAsStringSync('not a zip');
    await store.collectGarbage(db);
    expect(await stored(), hasLength(1));
    bad.deleteSync();
    await store.collectGarbage(db);
    expect(await stored(), isEmpty);
  });
}

Future<DiffResult> _preview(QeDatabase db, PackToImport read) async {
  final staging = StagingRepository(db);
  final batch = await staging.createBatch(
    sourceType: 'csv',
    sourceName: 'p',
    packUid: 'welding',
  );
  await staging.stageParsedPack(batch, read.pack);
  return staging.previewUpdate(batch);
}
