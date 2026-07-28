import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/stats/data/session_history_repository.dart';

void main() {
  late QeDatabase database;
  late SessionHistoryRepository repo;

  // ── helpers ──────────────────────────────────────────────────────────────
  Future<int> insertPack() => database
      .into(database.packs)
      .insert(
        PacksCompanion.insert(
          packUid: 'pack-hist-test',
          title: 'History Test Pack',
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

  Future<int> insertQuestion(int packId, int topicId) => database
      .into(database.questions)
      .insert(
        QuestionsCompanion.insert(
          packId: packId,
          topicId: topicId,
          questionUid: 'Q-001',
          contentHash: 'abc',
          qtype: 'mcq',
          stem: 'What is corrosion?',
          optionsJson: '["A","B"]',
          correctJson: '["A"]',
        ),
      );

  Future<int> insertSession({
    required String state,
    required int startedAt,
    int? endedAt,
    int answeredCount = 10,
    int correctCount = 8,
    int xpEarned = 40,
    String mode = 'daily',
  }) => database
      .into(database.sessions)
      .insert(
        SessionsCompanion.insert(
          startedAt: startedAt,
          endedAt: Value(endedAt),
          mode: mode,
          state: state,
          answeredCount: Value(answeredCount),
          correctCount: Value(correctCount),
          xpEarned: Value(xpEarned),
          queueJson: '[]',
        ),
      );

  setUp(() {
    database = QeDatabase.forTesting(NativeDatabase.memory());
    repo = SessionHistoryRepository(database);
  });

  tearDown(() async => database.close());

  // ── getCompletedSessions ─────────────────────────────────────────────────
  group('getCompletedSessions', () {
    test('returns only completed sessions', () async {
      await insertSession(state: 'completed', startedAt: 1000, endedAt: 2000);
      await insertSession(state: 'active', startedAt: 3000);
      await insertSession(state: 'completed', startedAt: 4000, endedAt: 5000);

      final sessions = await repo.getCompletedSessions();
      expect(sessions.length, 2);
      expect(sessions.every((s) => s.state == 'completed'), isTrue);
    });

    test('returns sessions ordered newest first', () async {
      await insertSession(state: 'completed', startedAt: 1000, endedAt: 1500);
      await insertSession(state: 'completed', startedAt: 5000, endedAt: 5500);
      await insertSession(state: 'completed', startedAt: 3000, endedAt: 3500);

      final sessions = await repo.getCompletedSessions();
      expect(sessions[0].startedAt, 5000);
      expect(sessions[1].startedAt, 3000);
      expect(sessions[2].startedAt, 1000);
    });

    test('returns empty list when no completed sessions', () async {
      await insertSession(state: 'active', startedAt: 1000);
      final sessions = await repo.getCompletedSessions();
      expect(sessions, isEmpty);
    });
  });

  // ── getSessionReviewItems ────────────────────────────────────────────────
  group('getSessionReviewItems', () {
    test('returns review items for the correct session', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);

      final sessionId = await insertSession(
        state: 'completed',
        startedAt: 1000,
        endedAt: 2000,
      );

      // Insert review log entry
      await database
          .into(database.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              questionId: qId,
              sessionId: sessionId,
              reviewedAt: 1500,
              wasCorrect: true,
              grade: 'good',
              responseMs: 2000,
              wasNew: false,
              reviewKind: 'review',
            ),
          );

      final items = await repo.getSessionReviewItems(sessionId);
      expect(items.length, 1);
      expect(items.first.isCorrect, isTrue);
      expect(items.first.question.questionUid, 'Q-001');
    });

    test('returns empty list for unknown session', () async {
      final items = await repo.getSessionReviewItems(9999);
      expect(items, isEmpty);
    });

    test('returns items in chronological order', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId1 = await insertQuestion(packId, topicId);
      final qId2 = await database
          .into(database.questions)
          .insert(
            QuestionsCompanion.insert(
              packId: packId,
              topicId: topicId,
              questionUid: 'Q-002',
              contentHash: 'def',
              qtype: 'mcq',
              stem: 'What is oxidation?',
              optionsJson: '["A","B"]',
              correctJson: '["B"]',
            ),
          );

      final sessionId = await insertSession(
        state: 'completed',
        startedAt: 1000,
        endedAt: 3000,
      );

      await database
          .into(database.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              questionId: qId2,
              sessionId: sessionId,
              reviewedAt: 2000,
              wasCorrect: false,
              grade: 'again',
              responseMs: 1000,
              wasNew: false,
              reviewKind: 'review',
            ),
          );
      await database
          .into(database.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              questionId: qId1,
              sessionId: sessionId,
              reviewedAt: 1500,
              wasCorrect: true,
              grade: 'good',
              responseMs: 800,
              wasNew: true,
              reviewKind: 'learn',
            ),
          );

      final items = await repo.getSessionReviewItems(sessionId);
      expect(items.length, 2);
      // Ordered by reviewedAt asc: qId1 (1500) then qId2 (2000)
      expect(items[0].question.questionUid, 'Q-001');
      expect(items[1].question.questionUid, 'Q-002');
    });
  });

  // ── durationMs helper ────────────────────────────────────────────────────
  group('durationMs', () {
    test('returns endedAt - startedAt when endedAt present', () async {
      final id = await insertSession(
        state: 'completed',
        startedAt: 1000,
        endedAt: 5500,
      );
      final session = (await repo.getCompletedSessions()).firstWhere(
        (s) => s.id == id,
      );
      expect(SessionHistoryRepository.durationMs(session), 4500);
    });

    test('returns null when endedAt is null', () async {
      final id = await insertSession(state: 'completed', startedAt: 1000);
      // Manually fetch since getCompletedSessions only returns completed
      final sessions = await repo.getCompletedSessions();
      final session = sessions.firstWhere((s) => s.id == id);
      expect(SessionHistoryRepository.durationMs(session), isNull);
    });
  });
}
