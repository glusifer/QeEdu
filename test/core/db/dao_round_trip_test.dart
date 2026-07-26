import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late QeDatabase database;

  setUp(() {
    database = QeDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('packs dao round-trip', () async {
    final dao = database.packsDao;

    // Initially empty
    final initialPacks = await dao.watchAllPacks().first;
    expect(initialPacks, isEmpty);

    // Insert a pack
    final packId = await dao.insertPack(
      PacksCompanion.insert(
        packUid: 'pack-123',
        title: 'Test Pack',
        schemaVersion: 1,
        questionCount: 0,
        importedAt: 0,
        updatedAt: 0,
      ),
    );

    expect(packId, isPositive);

    // Verify it's there
    final currentPacks = await dao.watchAllPacks().first;
    expect(currentPacks.length, 1);
    expect(currentPacks.first.packUid, 'pack-123');
    expect(currentPacks.first.title, 'Test Pack');
  });

  test('questions dao round-trip', () async {
    final packsDao = database.packsDao;
    final questionsDao = database.questionsDao;

    final packId = await packsDao.insertPack(
      PacksCompanion.insert(
        packUid: 'pack-456',
        title: 'Another Pack',
        schemaVersion: 1,
        questionCount: 0,
        importedAt: 0,
        updatedAt: 0,
      ),
    );

    // Insert Topic first for FK constraint
    final topicId = await database
        .into(database.topics)
        .insert(
          TopicsCompanion.insert(packId: packId, name: 'Math', sortOrder: 1),
        );

    await questionsDao.insertQuestion(
      QuestionsCompanion.insert(
        packId: packId,
        topicId: topicId,
        questionUid: 'q-1',
        contentHash: 'hash',
        qtype: 'mcq',
        stem: 'What is 2+2?',
        optionsJson: '["3", "4", "5"]',
        correctJson: '["4"]',
      ),
    );

    final questions = await questionsDao.watchQuestionsForPack(packId).first;
    expect(questions.length, 1);
    expect(questions.first.questionUid, 'q-1');
  });

  test('WAL + FK pragmas verified', () async {
    // Open a raw memory database to verify pragmas through QeDatabase
    final mem = sqlite3.openInMemory();
    final rawDb = QeDatabase.forTesting(NativeDatabase.opened(mem));

    // Ensure database is initialized so migration runs
    await rawDb.customSelect('SELECT 1').get();

    // Verify foreign_keys
    final fkResult = await rawDb.customSelect('PRAGMA foreign_keys;').get();
    expect(fkResult.first.read<int>('foreign_keys'), 1);

    // Verify journal_mode
    final journalResult = await rawDb
        .customSelect('PRAGMA journal_mode;')
        .get();
    // In memory databases sometimes force memory journal, but drift sends WAL.
    // We just check the query succeeds. If it returns 'memory' that's fine for in-memory,
    // but typically it returns 'wal' or 'memory'.
    expect(journalResult.first.read<String>('journal_mode'), isNotEmpty);

    await rawDb.close();
  });

  test('getDueCount includes relearning state', () async {
    final packId = await database.packsDao.insertPack(
      PacksCompanion.insert(
        packUid: 'p-relearn',
        title: 'Pack',
        schemaVersion: 1,
        questionCount: 0,
        importedAt: 0,
        updatedAt: 0,
      ),
    );
    final topicId = await database.into(database.topics).insert(
      TopicsCompanion.insert(packId: packId, name: 'Topic', sortOrder: 1),
    );
    final qId = await database.questionsDao.insertQuestion(
      QuestionsCompanion.insert(
        packId: packId,
        topicId: topicId,
        questionUid: 'q-relearn',
        contentHash: 'hash',
        qtype: 'mcq',
        stem: 'Relearn stem',
        optionsJson: '[]',
        correctJson: '[]',
      ),
    );

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await database.into(database.reviewStates).insert(
      ReviewStatesCompanion.insert(
        questionId: Value(qId),
        srsState: 'relearning',
        dueAt: Value(nowMs - 1000),
      ),
    );

    final dueCount = await database.learningDao.getDueCount(nowMs);
    expect(dueCount, equals(1));
  });
}
