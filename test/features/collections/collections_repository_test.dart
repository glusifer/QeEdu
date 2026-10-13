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
      'toggleStarred adds then removes from implicit Starred collection',
      () async {
        final packId = await insertPack();
        final topicId = await insertTopic(packId);
        final qId = await insertQuestion(packId, topicId, 'Q-1');

        expect(await repo.isStarred(qId), isFalse);

        await repo.toggleStarred(qId);
        expect(await repo.isStarred(qId), isTrue);

        final collections = await repo.watchCollections().first;
        expect(collections.single.collection.name, starredCollectionName);

        await repo.toggleStarred(qId);
        expect(await repo.isStarred(qId), isFalse);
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
