import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';

class TestClock implements Clock {
  final DateTime _now;
  const TestClock(this._now);

  @override
  DateTime now() => _now;
}

class MockStreakEngine implements StreakEngine {
  const MockStreakEngine();

  @override
  Future<void> evaluateCatchup(DateTime now) async {}

  @override
  Future<bool> evaluateGoalAfterReview(String dateKey, int nowMs) async =>
      false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockAchievementEngine implements AchievementEngine {
  const MockAchievementEngine();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late QeDatabase db;

  setUp(() async {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedPackAndQuestions(int count) async {
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'test_pack',
            title: 'Test Pack',
            schemaVersion: 1,
            questionCount: count,
            importedAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    final topicId = await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(
            packId: packId,
            name: 'Test Topic',
            sortOrder: 0,
          ),
        );
    for (int i = 1; i <= count; i++) {
      await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              id: Value(i),
              packId: packId,
              topicId: topicId,
              questionUid: 'q_$i',
              contentHash: 'hash_$i',
              qtype: 'single',
              stem: 'Question $i stem',
              optionsJson: jsonEncode(['A', 'B']),
              correctJson: jsonEncode([0]),
            ),
          );
      await db
          .into(db.reviewStates)
          .insert(
            ReviewStatesCompanion.insert(
              questionId: Value(i),
              srsState: 'fresh',
            ),
          );
    }
  }

  test('Session state notifier encodes queue to valid JSON on init', () async {
    await seedPackAndQuestions(5);
    final clock = TestClock(DateTime(2026, 1, 1));
    const config = SrsConfig();
    final queueBuilder = SessionQueueBuilder(db: db, config: config);
    const engine = QeSREngine(config: config);

    final notifier = SessionStateNotifier(
      db: db,
      config: config,
      queueBuilder: queueBuilder,
      engine: engine,
      gradeDeriver: const GradeDeriver(config),
      streakEngine: const MockStreakEngine(),
      achievementEngine: const MockAchievementEngine(),
      args: const SessionArgs(mode: 'daily'),
      clock: clock,
    );

    await pumpEventQueue();

    expect(notifier.state.queue.length, equals(5));

    final sessionRow = await db.select(db.sessions).getSingle();
    expect(sessionRow.state, equals('active'));
    expect(sessionRow.queueJson, equals('[1,2,3,4,5]'));

    final decoded = jsonDecode(sessionRow.queueJson) as List;
    expect(decoded, equals([1, 2, 3, 4, 5]));
  });

  test(
    'Session state notifier resumes session with 25-item queue using jsonDecode',
    () async {
      await seedPackAndQuestions(25);
      final qids = List.generate(25, (i) => i + 1);
      final sessionId = await db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              startedAt: DateTime.now().millisecondsSinceEpoch,
              mode: 'daily',
              state: 'active',
              queueJson: jsonEncode(qids),
              plannedCount: const Value(25),
              answeredCount: const Value(5),
            ),
          );

      final clock = TestClock(DateTime(2026, 1, 1));
      const config = SrsConfig();
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      const engine = QeSREngine(config: config);

      final notifier = SessionStateNotifier(
        db: db,
        config: config,
        queueBuilder: queueBuilder,
        engine: engine,
        gradeDeriver: const GradeDeriver(config),
        streakEngine: const MockStreakEngine(),
        achievementEngine: const MockAchievementEngine(),
        args: SessionArgs(mode: 'daily', resumeSessionId: sessionId),
        clock: clock,
      );

      await pumpEventQueue();

      expect(notifier.state.queue.length, equals(25));
      expect(notifier.state.queue.map((q) => q.id).toList(), equals(qids));
      expect(notifier.state.answeredCount, equals(5));
    },
  );

  test(
    'Session state notifier resumes session with empty queue using jsonDecode',
    () async {
      final sessionId = await db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              startedAt: DateTime.now().millisecondsSinceEpoch,
              mode: 'daily',
              state: 'active',
              queueJson: '[]',
              plannedCount: const Value(0),
              answeredCount: const Value(0),
            ),
          );

      final clock = TestClock(DateTime(2026, 1, 1));
      const config = SrsConfig();
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      const engine = QeSREngine(config: config);

      final notifier = SessionStateNotifier(
        db: db,
        config: config,
        queueBuilder: queueBuilder,
        engine: engine,
        gradeDeriver: const GradeDeriver(config),
        streakEngine: const MockStreakEngine(),
        achievementEngine: const MockAchievementEngine(),
        args: SessionArgs(mode: 'daily', resumeSessionId: sessionId),
        clock: clock,
      );

      await pumpEventQueue();

      expect(notifier.state.queue, isEmpty);
    },
  );

  test(
    'Session state notifier emits learning reviewKind for fresh card answer',
    () async {
      await seedPackAndQuestions(1);
      final clock = TestClock(DateTime(2026, 1, 1));
      const config = SrsConfig();
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      const engine = QeSREngine(config: config);

      final notifier = SessionStateNotifier(
        db: db,
        config: config,
        queueBuilder: queueBuilder,
        engine: engine,
        gradeDeriver: const GradeDeriver(config),
        streakEngine: const MockStreakEngine(),
        achievementEngine: const MockAchievementEngine(),
        args: const SessionArgs(mode: 'daily'),
        clock: clock,
      );

      await pumpEventQueue();

      await notifier.reveal(true, selectedIndices: [0]);
      await notifier.answer();

      final logs = await db.select(db.reviewLog).get();
      expect(logs.length, equals(1));
      expect(logs.first.reviewKind, equals('learning'));
    },
  );

  test(
    'Session state notifier builds queue from an explicit collection id list',
    () async {
      await seedPackAndQuestions(10);
      final clock = TestClock(DateTime(2026, 1, 1));
      const config = SrsConfig();
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      const engine = QeSREngine(config: config);

      // Collection contains ids 3, 7, 2 in that specific order — the queue
      // must preserve that order rather than re-sorting by pack/topic.
      final notifier = SessionStateNotifier(
        db: db,
        config: config,
        queueBuilder: queueBuilder,
        engine: engine,
        gradeDeriver: const GradeDeriver(config),
        streakEngine: const MockStreakEngine(),
        achievementEngine: const MockAchievementEngine(),
        args: const SessionArgs(mode: 'collection', questionIds: [3, 7, 2]),
        clock: clock,
      );

      await pumpEventQueue();

      expect(notifier.state.queue.map((q) => q.id).toList(), [3, 7, 2]);

      final sessionRow = await db.select(db.sessions).getSingle();
      expect(sessionRow.mode, equals('collection'));
    },
  );

  test(
    'Session state notifier excludes suspended cards from a collection queue',
    () async {
      await seedPackAndQuestions(3);
      await (db.update(db.reviewStates)..where((t) => t.questionId.equals(2)))
          .write(const ReviewStatesCompanion(isSuspended: Value(true)));

      final clock = TestClock(DateTime(2026, 1, 1));
      const config = SrsConfig();
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      const engine = QeSREngine(config: config);

      final notifier = SessionStateNotifier(
        db: db,
        config: config,
        queueBuilder: queueBuilder,
        engine: engine,
        gradeDeriver: const GradeDeriver(config),
        streakEngine: const MockStreakEngine(),
        achievementEngine: const MockAchievementEngine(),
        args: const SessionArgs(mode: 'collection', questionIds: [1, 2, 3]),
        clock: clock,
      );

      await pumpEventQueue();

      expect(notifier.state.queue.map((q) => q.id).toList(), [1, 3]);
    },
  );
}
