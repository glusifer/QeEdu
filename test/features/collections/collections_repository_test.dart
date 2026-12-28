import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';

void main() {
  late QeDatabase database;
  late CollectionsRepository repo;

  Future<int> insertPack() => database
      .into(database.packs)
      .insert(
        PacksCompanion.insert(
          packUid: 'pack-collections-test',
          title: 'Collections Test Pack',
          schemaVersion: 1,
          questionCount: 0,
          importedAt: 0,
          updatedAt: 0,
        ),
      );

  Future<int> insertTopic(int packId) => database
      .into(database.topics)
      .insert(
        TopicsCompanion.insert(packId: packId, name: 'Topic A', sortOrder: 1),
      );

  Future<int> insertQuestion(int packId, int topicId, String uid) async {
    final qId = await database
        .into(database.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: packId,
            topicId: topicId,
            questionUid: uid,
            contentHash: uid,
            qtype: 'mcq',
            stem: 'Stem $uid',
            optionsJson: '["A","B"]',
            correctJson: '["A"]',
          ),
        );
    await database.learningDao.ensureReviewStatesExist();
    return qId;
  }

  setUp(() {
    database = QeDatabase.forTesting(NativeDatabase.memory());
    repo = CollectionsRepository(database, const SystemClock());
  });

  tearDown(() async => database.close());

  group('CRUD', () {
    test('createCollection → watchCollections includes it', () async {
      final id = await repo.createCollection('Exam Day');
      final collections = await repo.watchCollections().first;
      expect(collections.length, 1);
      expect(collections.first.collection.id, id);
      expect(collections.first.collection.name, 'Exam Day');
      expect(collections.first.questionCount, 0);
    });

    test('renameCollection updates name', () async {
      final id = await repo.createCollection('Old Name');
      await repo.renameCollection(id, 'New Name');
      final collections = await repo.watchCollections().first;
      expect(collections.first.collection.name, 'New Name');
    });

    test('deleteCollection removes it and cascades items', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId, 'Q-1');

      final id = await repo.createCollection('Temp');
      await repo.addQuestion(id, qId);
      await repo.deleteCollection(id);

      final collections = await repo.watchCollections().first;
      expect(collections, isEmpty);
    });

    test('addQuestion/removeQuestion updates member count', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId, 'Q-1');

      final id = await repo.createCollection('Weak Spots');
      await repo.addQuestion(id, qId);
      var collections = await repo.watchCollections().first;
      expect(collections.first.questionCount, 1);

      await repo.removeQuestion(id, qId);
      collections = await repo.watchCollections().first;
      expect(collections.first.questionCount, 0);
    });

    test(
      'toggleStarred adds then removes from the starred collection',
      () async {
        final packId = await insertPack();
        final topicId = await insertTopic(packId);
        final qId = await insertQuestion(packId, topicId, 'Q-1');

        expect(await repo.watchStarredIds().first, isEmpty);

        await repo.toggleStarred(qId);
        expect(await repo.watchStarredIds().first, {qId});
        final collections = await repo.watchCollections().first;
        expect(collections.single.collection.isSystem, isTrue);

        await repo.toggleStarred(qId);
        expect(await repo.watchStarredIds().first, isEmpty);
      },
    );

    test('stars are kept apart from a collection the learner calls Starred '
        '(C-16)', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId, 'Q-1');
      final own = await repo.createCollection('Starred');

      await repo.toggleStarred(qId);
      expect(await repo.getQuestionIds(own), isEmpty);
      // Renaming or deleting that one leaves the stars alone.
      await repo.deleteCollection(own);
      expect(await repo.watchStarredIds().first, {qId});
    });

    test(
      'counts follow the questions, not only the collections (C-17)',
      () async {
        final packId = await insertPack();
        final topicId = await insertTopic(packId);
        final qId = await insertQuestion(packId, topicId, 'Q-1');
        final id = await repo.createCollection('Exam Day');

        final counts = repo.watchCollections().map(
          (c) => c.single.questionCount,
        );
        final seen = expectLater(counts, emitsInOrder([0, 1, 0]));
        await pumpEventQueue();
        await repo.addQuestion(id, qId);
        await pumpEventQueue();
        // A pack update removed the question.
        await (database.update(database.questions)
              ..where((q) => q.id.equals(qId)))
            .write(const QuestionsCompanion(isActive: Value(false)));
        await seen;
      },
    );

    test('watchCollectionQuestions returns joined question+topic', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId, 'Q-1');

      final id = await repo.createCollection('Review');
      await repo.addQuestion(id, qId);

      final questions = await repo.watchCollectionQuestions(id).first;
      expect(questions.length, 1);
      expect(questions.first.question.id, qId);
      expect(questions.first.topic.id, topicId);
    });

    test('getQuestionIds returns member ids for session launch', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final q1 = await insertQuestion(packId, topicId, 'Q-1');
      final q2 = await insertQuestion(packId, topicId, 'Q-2');

      final id = await repo.createCollection('Practice Set');
      await repo.addQuestion(id, q1);
      await repo.addQuestion(id, q2);

      final ids = await repo.getQuestionIds(id);
      expect(ids.toSet(), {q1, q2});
    });
  });
}
