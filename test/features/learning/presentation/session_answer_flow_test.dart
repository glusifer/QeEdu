import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/stats/data/session_history_repository.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

/// End-to-end tests through [SessionStateNotifier.answer], which reloads the
/// review state from the database for every answer (audit F-03/04/05/11/12/21).

class MutableClock implements Clock {
  MutableClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration d) => current = current.add(d);
}

class FakeStreakEngine implements StreakEngine {
  @override
  Future<bool> evaluateGoalAfterReview(String dateKey, int nowMs) async =>
      false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class RecordingAchievementEngine implements AchievementEngine {
  int? lifetimeXp;

  @override
  Future<void> evaluateSessionFinish(
    int answered,
    int correct,
    bool before0900,
  ) async {}

  @override
  Future<void> evaluateVolumeMetrics({
    required int lifetimeReviews,
    required int lifetimeXp,
    required int masteredCount,
    required int weakCures,
  }) async {
    this.lifetimeXp = lifetimeXp;
  }

  @override
  Future<void> evaluateMastery() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late QeDatabase db;
  final start = DateTime(2026, 3, 10, 12);

  setUp(() {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
  });

  tearDown(() => db.close());

  Future<void> seedQuestions(int count, {ReviewStatesCompanion? state}) async {
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p',
            title: 'P',
            schemaVersion: 1,
            questionCount: count,
            importedAt: 0,
            updatedAt: 0,
          ),
        );
    final topicId = await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(packId: packId, name: 'T', sortOrder: 0),
        );
    for (var i = 1; i <= count; i++) {
      await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              id: Value(i),
              packId: packId,
              topicId: topicId,
              questionUid: 'q_$i',
              contentHash: 'h_$i',
              qtype: 'single',
              stem: 'Q$i',
              optionsJson: jsonEncode(['A', 'B']),
              correctJson: jsonEncode([0]),
            ),
          );
      await db
          .into(db.reviewStates)
          .insert(
            (state ?? ReviewStatesCompanion.insert(srsState: 'fresh')).copyWith(
              questionId: Value(i),
            ),
          );
    }
  }

  Future<void> setMeta(String key, String value) => db
      .into(db.appMeta)
      .insertOnConflictUpdate(AppMetaEntry(key: key, value: value));

  Future<SessionStateNotifier> startSession(
    Clock clock, {
    StreakEngine? streak,
    AchievementEngine? achievements,
    SessionArgs args = const SessionArgs(),
  }) async {
    const config = SrsConfig();
    final notifier = SessionStateNotifier(
      db: db,
      config: config,
      queueBuilder: SessionQueueBuilder(db: db, config: config),
      engine: const QeSREngine(config: config),
      gradeDeriver: const GradeDeriver(config),
      streakEngine: streak ?? FakeStreakEngine(),
      achievementEngine: achievements ?? RecordingAchievementEngine(),
      args: args,
      clock: clock,
    );
    await pumpEventQueue();
    return notifier;
  }

  test('a double tap on Next records the answer once (F-03)', () async {
    await seedQuestions(2);
    final notifier = await startSession(MutableClock(start));

    await notifier.reveal(true, selectedIndices: [0]);
    await Future.wait([notifier.answer(), notifier.answer()]);

    expect(await db.select(db.reviewLog).get(), hasLength(1));
    expect(notifier.state.answeredCount, 1);
    expect(notifier.state.isSaving, isFalse);
  });

  test('a lapsed card re-graduates at interval × 0.5, not 1 day (F-04, '
      'spec §13.15 vector 3)', () async {
    await seedQuestions(
      1,
      state: ReviewStatesCompanion.insert(
        srsState: 'review',
        intervalDays: const Value(25),
        repetitions: const Value(5),
        dueAt: Value(start.millisecondsSinceEpoch - 1000),
      ),
    );
    final clock = MutableClock(start);
    final notifier = await startSession(clock);

    // again → relearning; then good, good through the relearning steps.
    for (final correct in [false, true, true]) {
      expect(notifier.state.currentQuestion?.id, 1);
      clock.advance(const Duration(seconds: 10));
      await notifier.reveal(correct, selectedIndices: [correct ? 0 : 1]);
      clock.advance(const Duration(minutes: 10));
      await notifier.answer();
    }

    final rs = await db.select(db.reviewStates).getSingle();
    expect(rs.srsState, 'review');
    expect(rs.intervalDays, 13);
  });

  test(
    'the one-day learning step waits for tomorrow (O-01, spec §13.6.2)',
    () async {
      await seedQuestions(1);
      final clock = MutableClock(start);
      final notifier = await startSession(clock);

      // Standard steps: same session, 10 minutes, 1 day.
      for (var i = 0; i < 2; i++) {
        clock.advance(const Duration(seconds: 10));
        await notifier.reveal(true, selectedIndices: [0]);
        clock.advance(const Duration(minutes: 10));
        await notifier.answer();
      }

      expect(notifier.state.status, SessionStatus.finished);
      final rs = await db.select(db.reviewStates).getSingle();
      expect(rs.srsState, 'learning');
      expect(rs.learningStep, 2);
      expect(rs.dueAt, DateTime(2026, 3, 11, 4).millisecondsSinceEpoch);
    },
  );

  test('the 10-minute step waits 10 minutes (spec §13.10.5)', () async {
    await seedQuestions(5);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);
    Future<void> answer(int id, {Duration reading = Duration.zero}) async {
      expect(notifier.state.currentQuestion?.id, id);
      clock.advance(const Duration(seconds: 10));
      await notifier.reveal(true, selectedIndices: [0]);
      clock.advance(reading);
      await notifier.answer();
    }

    for (final id in [1, 2, 3]) {
      await answer(id);
    }
    expect(notifier.state.queue, hasLength(5));

    // Now the first card is due, 10 minutes after its answer, but not yet the
    // second one.
    await answer(4, reading: const Duration(minutes: 9, seconds: 31));
    expect([for (final q in notifier.state.queue) q.id], [1, 2, 3, 4, 5, 1]);
    await answer(5);
    expect([for (final q in notifier.state.queue.skip(5)) q.id], [1, 2]);
  });

  test('a session does not wait for a step that is not due yet', () async {
    await seedQuestions(2);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);
    for (var i = 0; i < 2; i++) {
      await notifier.reveal(true, selectedIndices: [0]);
      await notifier.answer();
    }
    expect(notifier.state.status, SessionStatus.finished);

    // The next session starts with them.
    clock.advance(const Duration(minutes: 10));
    final next = await startSession(clock);
    expect([for (final q in next.state.queue) q.id], [1, 2]);
  });

  test('response time stops at reveal, not at Next (F-05)', () async {
    await seedQuestions(2);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);

    clock.advance(const Duration(seconds: 5));
    await notifier.reveal(true, selectedIndices: [0]);
    clock.advance(const Duration(seconds: 60)); // reading the explanation
    await notifier.answer();

    final log = await db.select(db.reviewLog).getSingle();
    expect(log.responseMs, 5000);
    expect(log.grade, isNot('hard'));
  });

  test('a finished session appears in the history (O-05)', () async {
    await seedQuestions(1);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);
    // A wrong answer comes back once, then the learning steps run out.
    for (final correct in [false, true, true]) {
      await notifier.reveal(correct, selectedIndices: [0]);
      clock.advance(const Duration(minutes: 10));
      await notifier.answer();
    }

    final past = (await SessionHistoryRepository(
      db,
    ).getFinishedSessions()).single;
    expect(past.id, notifier.sessionId);
    expect((past.answeredCount, past.correctCount), (3, 2));
  });

  test('answers feed the Retention and Velocity screens (C-06)', () async {
    await seedQuestions(
      1,
      state: ReviewStatesCompanion.insert(
        srsState: 'review',
        intervalDays: const Value(20),
        dueAt: Value(dueFrom(start, 0)),
      ),
    );
    final clock = MutableClock(start);
    final notifier = await startSession(clock);
    await notifier.reveal(true, selectedIndices: [0]);

    final log = await db.select(db.reviewLog).getSingle();
    expect(log.reviewKind, 'scheduled');
    expect(log.intervalBefore, 20);
    expect(log.intervalAfter, inInclusiveRange(48, 52));
    expect((log.easeBefore, log.easeAfter), (2.5, 2.5));

    final stats = StatsRepository(db, clock);
    expect((await stats.getRetention(30)).matureRate, 1);
    expect((await stats.getLearningVelocity(12)).last.count, 1);
  });

  test('time away from the app is not response time (O-02)', () async {
    await seedQuestions(1);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);

    clock.advance(const Duration(seconds: 4));
    notifier.pauseTimer();
    clock.advance(const Duration(minutes: 30));
    notifier.resumeTimer();
    clock.advance(const Duration(seconds: 3));
    await notifier.reveal(true, selectedIndices: [0]);

    final log = await db.select(db.reviewLog).getSingle();
    expect(log.responseMs, 7000);
    expect(log.grade, 'good');
  });

  test('watching a video is not response time', () async {
    await seedQuestions(2);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);

    clock.advance(const Duration(seconds: 2));
    notifier.pauseTimer(PauseReason.media);
    clock.advance(const Duration(seconds: 40));
    // The phone is locked for a while in the middle of it.
    notifier.pauseTimer();
    clock.advance(const Duration(minutes: 5));
    notifier.resumeTimer();
    clock.advance(const Duration(seconds: 20));
    notifier.resumeTimer(PauseReason.media);
    clock.advance(const Duration(seconds: 3));
    // Answered while it plays a second time.
    notifier.pauseTimer(PauseReason.media);
    clock.advance(const Duration(seconds: 30));
    await notifier.reveal(true, selectedIndices: [0]);
    await notifier.answer();

    // The next question starts with a running clock.
    clock.advance(const Duration(seconds: 6));
    await notifier.reveal(true, selectedIndices: [0]);

    final log = await db.select(db.reviewLog).get();
    expect([for (final row in log) row.responseMs], [5000, 6000]);
  });

  test('listening to a word is not response time', () async {
    await seedQuestions(2);
    final clock = MutableClock(start);
    final notifier = await startSession(clock);

    clock.advance(const Duration(seconds: 2));
    notifier.pauseTimer(PauseReason.speech);
    clock.advance(const Duration(seconds: 8));
    notifier.resumeTimer(PauseReason.speech);
    clock.advance(const Duration(seconds: 3));
    await notifier.reveal(true, selectedIndices: [0]);
    // The word is cut off by going on, so its end is never reported.
    notifier.pauseTimer(PauseReason.speech);
    await notifier.answer();

    clock.advance(const Duration(seconds: 6));
    await notifier.reveal(true, selectedIndices: [0]);

    final log = await db.select(db.reviewLog).get();
    expect([for (final row in log) row.responseMs], [5000, 6000]);
  });

  test(
    'a stored response time is at most two minutes (spec §13.4.2)',
    () async {
      await seedQuestions(1);
      final clock = MutableClock(start);
      final notifier = await startSession(clock);

      clock.advance(const Duration(minutes: 9));
      await notifier.reveal(true, selectedIndices: [0]);

      expect((await db.select(db.reviewLog).getSingle()).responseMs, 120000);
    },
  );

  test('the answer and the session row commit together (F-21)', () async {
    await seedQuestions(2);
    final notifier = await startSession(MutableClock(start));

    // Simulate a crash at the session-row update, after the answer write.
    await db.customStatement(
      'CREATE TRIGGER crash BEFORE UPDATE ON sessions '
      "BEGIN SELECT RAISE(ABORT, 'crash'); END",
    );
    await notifier.reveal(true, selectedIndices: [0]);
    await expectLater(notifier.answer(), throwsA(anything));

    // Nothing from that answer may survive on its own.
    expect(await db.select(db.reviewLog).get(), isEmpty);
    final rs = await (db.select(
      db.reviewStates,
    )..where((t) => t.questionId.equals(1))).getSingle();
    expect(rs.srsState, 'fresh');

    // Not stuck: once the fault clears, the same answer lands once.
    await db.customStatement('DROP TRIGGER crash');
    await notifier.answer();
    expect(await db.select(db.reviewLog).get(), hasLength(1));
    expect((await db.select(db.sessions).getSingle()).answeredCount, 1);
  });

  test('streak multiplier uses the streak at session start (F-12)', () async {
    await seedQuestions(1);
    await setMeta('streak_current', '0');
    final notifier = await startSession(MutableClock(start));

    // The streak grows mid-session (goal met) — must not boost this session.
    await setMeta('streak_current', '30');
    await notifier.reveal(true, selectedIndices: [0]);
    await notifier.answer(); // fresh → learning, re-queued
    await notifier.reveal(true, selectedIndices: [0]);
    await notifier.answer();
    while (notifier.state.status != SessionStatus.finished) {
      await notifier.reveal(true, selectedIndices: [0]);
      await notifier.answer();
    }

    final base = notifier.state.baseXpEarnedInSession;
    expect(notifier.state.finalXp, base + 20); // queue bonus, no ×1.2
  });

  test('achievements get lifetime XP, not session XP (F-11)', () async {
    await seedQuestions(1);
    await db
        .into(db.dailyStats)
        .insert(
          const DailyStatsCompanion(
            dateKey: Value('2020-01-01'),
            xpEarned: Value(9000),
          ),
        );
    final achievements = RecordingAchievementEngine();
    final notifier = await startSession(
      MutableClock(start),
      achievements: achievements,
    );

    while (notifier.state.status != SessionStatus.finished) {
      await notifier.reveal(true, selectedIndices: [0]);
      await notifier.answer();
    }

    expect(achievements.lifetimeXp, 9000 + notifier.state.finalXp);
  });
  test('an answer is saved when it is revealed, so closing before Next '
      'keeps it (spec §13.4.3, §13.10.6)', () async {
    await seedQuestions(2);
    final notifier = await startSession(MutableClock(start));
    final first = notifier.state.currentQuestion!.id;

    await notifier.reveal(true, selectedIndices: [0]);
    await notifier.abandon();

    final logs = await db.select(db.reviewLog).get();
    expect(logs.map((l) => l.questionId), [first]);
    final session = await db.select(db.sessions).getSingle();
    expect(session.answeredCount, 1);
    expect(session.state, 'abandoned');
  });

  group('resuming', () {
    final clock = MutableClock(start);

    Future<SessionStateNotifier> resume() async => startSession(
      clock,
      args: SessionArgs(
        resumeSessionId: (await db.select(db.sessions).getSingle()).id,
      ),
    );

    test('keeps the points and answers from before (C-15, G-10)', () async {
      await seedQuestions(3);
      final before = await startSession(
        clock,
        args: const SessionArgs(disableSrsRepeats: true),
      );
      await before.reveal(true, selectedIndices: [0]);
      await before.answer();
      final earned = before.state.baseXpEarnedInSession;
      expect(earned, greaterThan(0));

      final after = await resume();
      expect(after.state.baseXpEarnedInSession, earned);
      expect(after.state.xpTotalBefore, before.state.xpTotalBefore);
      expect(after.state.userResponses, hasLength(1));
      // "Every question once" still holds, so nothing is repeated.
      expect(after.state.isSingleRun, isTrue);
      while (after.state.status != SessionStatus.finished) {
        await after.reveal(false, selectedIndices: [1]);
        await after.answer();
      }
      expect(after.state.answeredCount, 3);
      expect(after.state.userResponses, hasLength(3));
      final row = await db.select(db.sessions).getSingle();
      expect(row.xpEarned, after.state.finalXp);
      expect(after.state.finalXp, greaterThan(earned));
    });

    test(
      'finishes when the last answer was the last question (O-03)',
      () async {
        await seedQuestions(1);
        final before = await startSession(
          clock,
          args: const SessionArgs(disableSrsRepeats: true),
        );
        // Closed after the answer was shown, before "Next".
        await before.reveal(true, selectedIndices: [0]);

        final after = await resume();
        expect(after.state.status, SessionStatus.finished);
        expect(after.state.answeredCount, 1);
        expect((await db.select(db.sessions).getSingle()).state, 'finished');
      },
    );

    test('brings back a step that fell due in between', () async {
      await seedQuestions(3);
      final before = await startSession(clock);
      await before.reveal(true, selectedIndices: [0]);
      await before.answer();
      expect(before.state.queue, hasLength(3));

      clock.advance(const Duration(minutes: 11));
      final after = await resume();
      expect(after.state.currentQuestion?.id, 2);
      expect([for (final q in after.state.queue) q.id], [1, 2, 3, 1]);
      expect(after.state.totalQuestions, 3);
    });

    test('keeps its place when a pack update hid questions (O-03)', () async {
      await seedQuestions(5);
      final before = await startSession(
        clock,
        args: const SessionArgs(disableSrsRepeats: true),
      );
      for (var i = 0; i < 2; i++) {
        await before.reveal(true, selectedIndices: [0]);
        await before.answer();
      }
      final queue = [for (final q in before.state.queue) q.id];
      // One answered question and one still to come.
      await (db.update(db.questions)
            ..where((q) => q.id.isIn([queue[0], queue[3]])))
          .write(const QuestionsCompanion(isActive: Value(false)));

      for (final next in [queue[2], queue[4]]) {
        // Resumed twice: the stored place must stay right after an answer.
        final after = await resume();
        expect(after.state.currentQuestion?.id, next);
        expect(after.state.totalQuestions, 3);
        await after.reveal(true, selectedIndices: [0]);
        await after.answer();
      }
      expect((await db.select(db.sessions).getSingle()).state, 'finished');
    });

    test('an unanswered session whose questions are gone just ends', () async {
      await seedQuestions(2);
      await startSession(clock);
      await db
          .update(db.questions)
          .write(const QuestionsCompanion(isActive: Value(false)));
      final after = await resume();
      expect(after.state.status, SessionStatus.finished);
      expect((await db.select(db.sessions).getSingle()).state, 'abandoned');
    });
  });

  test('a failure while finishing can be tried again without counting '
      'anything twice (C-13)', () async {
    await seedQuestions(1);
    final notifier = await startSession(
      MutableClock(start),
      args: const SessionArgs(disableSrsRepeats: true),
    );
    await notifier.reveal(true, selectedIndices: [0]);
    await db.customStatement(
      'CREATE TRIGGER full BEFORE UPDATE OF state ON sessions '
      "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );
    await expectLater(notifier.answer(), throwsA(anything));
    await db.customStatement('DROP TRIGGER full');
    await notifier.answer();

    expect(notifier.state.status, SessionStatus.finished);
    expect(await db.select(db.reviewLog).get(), hasLength(1));
    expect(await db.learningDao.getLifetimeXp(), notifier.state.finalXp);
  });

  test('a session finished after the study day has changed keeps its bonus '
      '(C-36)', () async {
    await seedQuestions(1);
    final clock = MutableClock(DateTime(2026, 3, 11, 3, 59));
    final notifier = await startSession(
      clock,
      args: const SessionArgs(disableSrsRepeats: true),
    );
    await notifier.reveal(true, selectedIndices: [0]);
    clock.current = DateTime(2026, 3, 11, 4, 1);
    await notifier.answer();

    expect(
      notifier.state.finalXp,
      greaterThan(notifier.state.baseXpEarnedInSession),
    );
    final day = await db.select(db.dailyStats).getSingle();
    expect(day.dateKey, '2026-03-10');
    expect(day.xpEarned, notifier.state.finalXp);
  });
}
