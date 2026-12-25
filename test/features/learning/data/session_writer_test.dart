import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/data/session_writer.dart';
import 'package:qe_edu/features/learning/domain/answer_processor.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

import '../../../support/study_db.dart';

class MockStreakEngine implements StreakEngine {
  final bool goalMetResult;
  MockStreakEngine({this.goalMetResult = false});

  @override
  Future<bool> evaluateGoalAfterReview(String dateKey, int nowMs) async =>
      goalMetResult;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late QeDatabase db;

  setUp(() {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
  });

  tearDown(() async {
    await db.close();
  });

  test('SessionWriter writes all components on answer', () async {
    final writer = SessionWriter(
      db: db,
      streakEngine: MockStreakEngine(goalMetResult: true),
    );

    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p1',
            title: 'Test Pack',
            schemaVersion: 1,
            questionCount: 1,
            importedAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    final topicId = await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(packId: packId, name: 'Topic 1', sortOrder: 0),
        );
    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            id: const Value(1),
            packId: packId,
            topicId: topicId,
            questionUid: 'q1',
            contentHash: 'hash',
            qtype: 'single',
            stem: 'stem',
            optionsJson: '[]',
            correctJson: '[]',
            difficulty: const Value(1),
            isActive: const Value(true),
          ),
        );

    await db
        .into(db.appMeta)
        .insert(const AppMetaEntry(key: 'xp_total', value: '10'));
    await db
        .into(db.appMeta)
        .insert(const AppMetaEntry(key: 'weak_cures_total', value: '2'));
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            id: const Value(1),
            startedAt: DateTime.now().millisecondsSinceEpoch,
            mode: 'daily',
            state: 'active',
            queueJson: '[]',
            plannedCount: const Value(1),
          ),
        );

    const question = Question(
      id: 1,
      packId: 1,
      topicId: 1,
      questionUid: 'q1',
      contentHash: 'hash',
      qtype: 'single',
      stem: 'stem',
      optionsJson: '[]',
      correctJson: '[]',
      difficulty: 1,
      explanation: '',
      isActive: true,
      mediaJson: '[]',
      reference: '',
      subtopic: '',
      tags: '',
    );

    const outcome = AnswerOutcome(
      next: ReviewSnapshot(srsState: SrsState.learning, consecutiveCorrect: 1),
      grade: Grade.good,
      newWeak: false,
      cured: true,
      answerXp: 15,
      reviewKind: 'learning',
    );

    final now = DateTime(2026, 1, 1);

    final goalNewlyMet = await writer.writeAnswerOutcome(
      question: question,
      oldSnapshot: const ReviewSnapshot(srsState: SrsState.fresh),
      oldStateRow: null,
      outcome: outcome,
      isCorrect: true,
      responseMs: 5000,
      now: now,
      sessionId: 1,
      wasWeak: true,
    );

    expect(goalNewlyMet, isTrue);

    // Verify ReviewStates
    final rs = await (db.select(
      db.reviewStates,
    )..where((t) => t.questionId.equals(1))).getSingle();
    expect(rs.srsState, equals('learning'));
    expect(rs.isWeak, isFalse);

    // Verify DailyStats (15 xp + 30 goal bonus = 45)
    final stats = await db.select(db.dailyStats).getSingle();
    expect(stats.xpEarned, equals(45));
    // The goal bonus is XP, not another answer (audit C-07).
    expect(stats.reviewsDone, equals(1));
    expect(stats.correctDone, equals(1));
    expect(stats.timeMs, equals(5000));

    // Verify AppMeta
    final totalXpRow = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('xp_total'))).getSingle();
    expect(totalXpRow.value, equals('55')); // 10 initial + 15 answer + 30 goal

    final curesRow = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('weak_cures_total'))).getSingle();
    expect(curesRow.value, equals('3')); // 2 initial + 1 cure

    // Verify ReviewLog
    final log = await db.select(db.reviewLog).getSingle();
    expect(log.wasCorrect, isTrue);
    expect(log.grade, equals('good'));
  });

  test(
    '13.15 example 10: the 20th answer of the day earns the goal bonus',
    () async {
      final now = DateTime(2026, 1, 1, 12);
      await seedPack(db, chapters: {'T': 5});
      await db
          .into(db.dailyStats)
          .insert(
            DailyStatsCompanion.insert(
              dateKey: '2026-01-01',
              reviewsDone: const Value(18),
            ),
          );
      final writer = SessionWriter(
        db: db,
        streakEngine: StreakEngine(db: db, config: const SrsConfig()),
      );

      final crossed = <bool>[];
      for (final question in (await db.select(db.questions).get()).take(3)) {
        crossed.add(
          await writer.writeAnswerOutcome(
            question: question,
            oldSnapshot: const ReviewSnapshot(srsState: SrsState.fresh),
            oldStateRow: null,
            outcome: const AnswerOutcome(
              next: ReviewSnapshot(srsState: SrsState.learning),
              grade: Grade.good,
              newWeak: false,
              cured: false,
              answerXp: 10,
              reviewKind: 'learning',
            ),
            isCorrect: true,
            responseMs: 5000,
            now: now,
            sessionId: 1,
            wasWeak: false,
          ),
        );
      }

      expect(crossed, [false, true, false]);
      expect((await db.select(db.dailyStats).getSingle()).xpEarned, 60);
    },
  );
}
