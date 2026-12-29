import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/search/data/search_repository.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

ParsedQuestion _q(
  String id, {
  String? stem,
  String topic = 'Audits',
  String reference = '',
}) => ParsedQuestion(
  id: id,
  type: 'single',
  question: stem ?? 'Stem $id',
  options: const ['A', 'B'],
  correctIndices: const [0],
  topic: topic,
  difficulty: 3,
  tags: const [],
  reference: reference,
);

ParsedPack _pack(
  List<ParsedQuestion> questions, {
  int version = 1,
  String title = 'ISO 9001',
}) => ParsedPack(
  metadata: ParsedMetadata(
    packId: 'iso-9001',
    title: title,
    version: version,
    language: 'en',
  ),
  questions: questions,
  findings: const [],
);

/// Updating an installed pack keeps what the learner built on it
/// (audit C-01, O-04).
void main() {
  late QeDatabase db;
  late ImportRepository repository;
  late LibraryRepository library;
  const clock = SystemClock();

  setUp(() {
    db = QeDatabase.forTesting(NativeDatabase.memory());
    repository = ImportRepository(db, clock);
    library = LibraryRepository(db, clock);
  });

  tearDown(() => db.close());

  Future<Question> question(String uid) => (db.select(
    db.questions,
  )..where((q) => q.questionUid.equals(uid))).getSingle();

  Future<Pack> pack() => db.select(db.packs).getSingle();

  /// Gives [uid] a mature schedule that is due now.
  Future<void> study(String uid) async {
    final q = await question(uid);
    await (db.update(
      db.reviewStates,
    )..where((r) => r.questionId.equals(q.id))).write(
      ReviewStatesCompanion(
        srsState: const Value('review'),
        intervalDays: const Value(45),
        repetitions: const Value(6),
        isWeak: const Value(true),
        dueAt: Value(clock.now().millisecondsSinceEpoch - 1000),
      ),
    );
  }

  Future<ReviewState> stateOf(String uid) async {
    final q = await question(uid);
    return (db.select(
      db.reviewStates,
    )..where((r) => r.questionId.equals(q.id))).getSingle();
  }

  test('progress, notes, stars and links survive an update', () async {
    await repository.writeNewPack(_pack([_q('q1'), _q('q2')]));
    await study('q1');
    final before = await question('q1');
    await db
        .into(db.questionNotes)
        .insert(
          QuestionNotesCompanion.insert(
            questionId: Value(before.id),
            body: 'my note',
            updatedAt: 1,
          ),
        );
    final collections = CollectionsRepository(db, clock);
    await collections.toggleStarred(before.id);
    final certId = await db
        .into(db.certifications)
        .insert(
          CertificationsCompanion.insert(
            name: 'CQE',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    final packBefore = await pack();
    await db
        .into(db.certificationPacks)
        .insert(
          CertificationPacksCompanion.insert(
            certId: certId,
            packId: packBefore.id,
          ),
        );
    await library.markIntroSeen(before.topicId);

    await repository.writeNewPack(
      _pack([_q('q1', stem: 'Reworded'), _q('q2'), _q('q3')], version: 2),
    );

    final after = await question('q1');
    expect(after.id, before.id);
    expect(after.stem, 'Reworded');
    expect((await stateOf('q1')).intervalDays, 45);
    expect((await stateOf('q3')).srsState, 'fresh');
    expect((await db.select(db.questionNotes).getSingle()).body, 'my note');
    expect(await collections.watchStarredIds().first, contains(after.id));
    expect(await db.select(db.certificationPacks).get(), hasLength(1));
    expect((await db.select(db.topics).getSingle()).introSeen, isTrue);

    final packAfter = await pack();
    expect(packAfter.id, packBefore.id);
    expect(packAfter.version, 2);
    expect(packAfter.questionCount, 3);
    // New-card order follows importedAt, so an update must not move the pack.
    expect(packAfter.importedAt, packBefore.importedAt);

    final hits = await SearchRepository(db).search('Reworded');
    expect(hits.map((h) => h.question.id), [after.id]);
  });

  test('a paused pack stays paused after an update', () async {
    await repository.writeNewPack(_pack([_q('q1')]));
    await db.packsDao.setPaused((await pack()).id, true);
    await repository.writeNewPack(_pack([_q('q1'), _q('q2')], version: 2));
    expect((await pack()).version, 2);
    expect((await pack()).isPaused, isTrue);
  });

  test('a question removed from the pack is hidden, not lost', () async {
    await repository.writeNewPack(_pack([_q('q1'), _q('q2', topic: 'Old')]));
    await study('q2');
    final q2 = await question('q2');
    final collections = CollectionsRepository(db, clock);
    await collections.toggleStarred(q2.id);

    await repository.writeNewPack(_pack([_q('q1')], version: 2));

    final nowMs = clock.now().millisecondsSinceEpoch;
    final dao = db.learningDao;
    final stats = StatsRepository(db, clock);
    final packId = (await pack()).id;
    expect((await question('q2')).isActive, isFalse);
    expect(await dao.getDueReviewCards(nowMs, 10), isEmpty);
    expect(await dao.getWeakPracticeCards(10, const []), isEmpty);
    expect(await dao.getDueCount(nowMs), 0);
    expect(await dao.getWeakCount(), 0);
    expect(await dao.getWeakCountForIds([q2.id]), 0);
    expect(
      (await dao.getCustomPracticeCards(
        10,
        dueBeforeMs: nowMs,
        includeNew: true,
      )).map((q) => q.questionUid),
      ['q1'],
    );
    expect(await stats.getMasteredCount(), 0);
    expect(await stats.getWeakCount(), 0);
    expect((await stats.getDueForecast(1)).single.dueCount, 0);
    expect(await SearchRepository(db).search('Stem q2'), isEmpty);
    expect(
      await db.questionsDao.watchCount((
        packId: packId,
        topicId: null,
        qtype: null,
      )).first,
      1,
    );
    expect(
      (await library.watchChapterStats(packId).first).map((c) => c.topic.name),
      ['Audits'],
    );
    final starred = (await collections.watchCollections().first).single;
    expect(starred.questionCount, 0);
    expect(await collections.getQuestionIds(starred.collection.id), isEmpty);
    expect(
      await collections.watchCollectionQuestions(starred.collection.id).first,
      isEmpty,
    );

    // A later version brings it back with its schedule and star.
    await repository.writeNewPack(
      _pack([_q('q1'), _q('q2', topic: 'Old')], version: 3),
    );
    expect((await question('q2')).isActive, isTrue);
    expect((await stateOf('q2')).intervalDays, 45);
    expect(await dao.getDueCount(nowMs), 1);
    expect(await collections.watchStarredIds().first, contains(q2.id));
  });

  test('an unstudied question removed from the pack is not new', () async {
    await repository.writeNewPack(_pack([_q('q1'), _q('q2')]));
    await repository.writeNewPack(_pack([_q('q1')], version: 2));

    expect(await db.learningDao.getNewLeftToday(10, 0), 1);
    expect((await db.learningDao.getNewCards(10)).map((q) => q.questionUid), [
      'q1',
    ]);
  });

  test('a question moved to another chapter keeps its progress', () async {
    await repository.writeNewPack(_pack([_q('q1', topic: 'Old name')]));
    await study('q1');

    await repository.writeNewPack(
      _pack([_q('q1', topic: 'New name')], version: 2),
    );

    expect((await stateOf('q1')).intervalDays, 45);
    // The chapter nothing belongs to any more is gone.
    final topics = await db.select(db.topics).get();
    expect(topics.map((t) => t.name), ['New name']);
    expect((await question('q1')).topicId, topics.single.id);
  });

  test('an interrupted update leaves the installed pack as it was', () async {
    final many = [for (var i = 0; i < 1200; i++) _q('q$i')];
    await repository.writeNewPack(_pack(many));
    await study('q7');

    await expectLater(
      repository.writeNewPack(
        _pack([for (var i = 0; i < 1200; i++) _q('q$i', stem: 'v2 $i')]),
        onProgress: (processed, total) {
          if (processed < total) throw StateError('interrupted');
        },
      ),
      throwsStateError,
    );

    expect(await db.select(db.questions).get(), hasLength(1200));
    expect((await question('q0')).stem, 'Stem q0');
    expect((await stateOf('q7')).intervalDays, 45);
  });

  test(
    'a renamed pack keeps the learner title, others follow the file',
    () async {
      await repository.writeNewPack(_pack([_q('q1')]));
      await repository.writeNewPack(
        _pack([_q('q1')], version: 2, title: 'ISO 9001:2026'),
      );
      expect((await pack()).title, 'ISO 9001:2026');

      await library.renamePack((await pack()).id, 'My exam');
      await repository.writeNewPack(
        _pack([_q('q1')], version: 3, title: 'ISO 9001:2027'),
      );
      expect((await pack()).title, 'My exam');
    },
  );

  test('the preview counts what the update would do', () async {
    await repository.writeNewPack(
      _pack([_q('q1'), _q('q2'), _q('q3'), _q('q4')]),
    );
    final next = _pack([
      _q('q1'),
      _q('q2', stem: 'STEM Q2'), // only the casing changed
      _q('q3', reference: 'ISO 9001:2015 8.4'),
      _q('q5'),
    ], version: 2);
    final staging = StagingRepository(db);
    final batchId = await staging.createBatch(
      sourceType: 'csv',
      sourceName: 'v2.csv',
      packUid: 'iso-9001',
    );
    await staging.stageParsedPack(batchId, next);

    final diff = await staging.previewUpdate(batchId);

    expect(diff.addCount, 1);
    expect(diff.updateCount, 2);
    expect(diff.removeCount, 1);
    expect(diff.unchangedCount, 1);
    // Nothing is written until the learner confirms.
    expect((await question('q3')).reference, isEmpty);

    await repository.writeNewPack(next, batchId: batchId);
    expect((await question('q3')).reference, 'ISO 9001:2015 8.4');
    expect(await db.select(db.importBatches).get(), hasLength(2));
  });
}
