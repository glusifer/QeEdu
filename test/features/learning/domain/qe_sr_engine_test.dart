import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';

void main() {
  group('QeSREngine', () {
    const config = SrsConfig();
    const engine = QeSREngine(config: config);

    test('fresh -> first answer correctly enters learning step 0', () {
      const state = ReviewSnapshot(srsState: SrsState.fresh);
      final now = DateTime(2023, 1, 1, 12, 0);

      // Suppose we grade it Good
      final result = engine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test1',
      );

      expect(result.srsState, SrsState.learning);
      // It processes step 0 -> good -> step 1
      expect(result.learningStep, 1);
      expect(result.consecutiveCorrect, 1);
      // Next step is 10 min
      expect(result.dueAt, now.millisecondsSinceEpoch + 10 * 60 * 1000);
    });

    test('learning -> again resets step', () {
      const state = ReviewSnapshot(
        srsState: SrsState.learning,
        learningStep: 1,
        consecutiveCorrect: 1,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.again,
        now: now,
        questionUid: 'test2',
      );

      expect(result.srsState, SrsState.learning);
      expect(result.learningStep, 0);
      expect(result.consecutiveCorrect, 0);
      expect(result.dueAt, now.millisecondsSinceEpoch); // Due immediately
    });

    test('learning -> easy graduates immediately', () {
      const state = ReviewSnapshot(
        srsState: SrsState.learning,
        learningStep: 0,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.easy,
        now: now,
        questionUid: 'test3',
      );

      expect(result.srsState, SrsState.review);
      expect(result.intervalDays, 4);
      expect(result.ease, 2.65); // 2.5 + 0.15
      // 4 days from now at 04:00
      expect(result.dueAt, DateTime(2023, 1, 5, 4, 0).millisecondsSinceEpoch);
    });

    test('review -> good applies ease multiplier', () {
      const state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 10,
        ease: 2.5,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test4',
      );

      expect(result.srsState, SrsState.review);
      // 10 * 2.5 = 25
      // Fuzz might apply. For 'test4|25'
      // Assume fuzzed
      expect(result.intervalDays, greaterThanOrEqualTo(23));
      expect(result.intervalDays, lessThanOrEqualTo(27));
      expect(result.ease, 2.5);
    });

    test('review -> again enters relearning and applies SM-2 ease penalty', () {
      const state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 100,
        ease: 2.5,
        repetitions: 5,
        consecutiveCorrect: 10,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.again,
        now: now,
        questionUid: 'test5',
      );

      expect(result.srsState, SrsState.relearning);
      expect(result.learningStep, 0);
      expect(result.lapses, 1);
      expect(result.repetitions, 0);
      expect(result.consecutiveCorrect, 0);
      expect(result.intervalBeforeLapse, 100);
      expect(result.ease, closeTo(2.30, 0.001)); // 2.50 + (-0.20)
    });

    test('review -> again clamps ease to minEase floor (1.30)', () {
      const state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 10,
        ease: 1.40,
        repetitions: 2,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.again,
        now: now,
        questionUid: 'test6',
      );

      // 1.40 + (-0.20) = 1.20, clamped to minEase (1.30)
      expect(result.ease, closeTo(1.30, 0.001));
    });

    test('learning -> hard repeats current step delay', () {
      const state = ReviewSnapshot(
        srsState: SrsState.learning,
        learningStep: 1,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.hard,
        now: now,
        questionUid: 'test_hard_learning',
      );

      // Step 1 delay is 10 min
      expect(result.dueAt, now.millisecondsSinceEpoch + 10 * 60 * 1000);
    });

    test('a step the current preset lacks counts as its last one (C-08)', () {
      const gentle = QeSREngine(config: config, useGentleSteps: true);
      final now = DateTime(2023, 1, 1, 12, 0);

      // Step 2 of Standard; Gentle has steps 0 and 1 (one day).
      const learning = ReviewSnapshot(
        srsState: SrsState.learning,
        learningStep: 2,
      );
      final hard = gentle.processAnswer(
        state: learning,
        grade: Grade.hard,
        now: now,
        questionUid: 'q',
      );
      expect(hard.learningStep, 1);
      expect(hard.dueAt, DateTime(2023, 1, 2, 4).millisecondsSinceEpoch);
      final good = gentle.processAnswer(
        state: learning,
        grade: Grade.good,
        now: now,
        questionUid: 'q',
      );
      expect(good.srsState, SrsState.review);

      final relearning = gentle.processAnswer(
        state: const ReviewSnapshot(
          srsState: SrsState.relearning,
          learningStep: 1,
          intervalDays: 10,
        ),
        grade: Grade.hard,
        now: now,
        questionUid: 'q',
      );
      expect(relearning.learningStep, 0);
    });

    test('learning -> good on step 1 advances to day step (1440m)', () {
      const state = ReviewSnapshot(
        srsState: SrsState.learning,
        learningStep: 1,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test_good_step2',
      );

      expect(result.learningStep, 2);
      expect(result.dueAt, isNotNull);
    });

    test('learning -> good on final step graduates to review', () {
      const state = ReviewSnapshot(
        srsState: SrsState.learning,
        learningStep: 2,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test_grad',
      );

      expect(result.srsState, SrsState.review);
      expect(result.intervalDays, 1);
      expect(result.repetitions, 1);
    });

    test('relearning -> good graduates with lapseIntervalFactor', () {
      const state = ReviewSnapshot(
        srsState: SrsState.relearning,
        learningStep: 1,
        intervalBeforeLapse: 10,
        repetitions: 3,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test_relearning_grad',
      );

      expect(result.srsState, SrsState.review);
      expect(result.repetitions, 4);
    });

    test('relearning -> easy graduates with min 2 days interval', () {
      const state = ReviewSnapshot(
        srsState: SrsState.relearning,
        learningStep: 0,
        intervalBeforeLapse: 1,
        repetitions: 2,
        ease: 2.3,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.easy,
        now: now,
        questionUid: 'test_relearn_easy',
      );

      expect(result.srsState, SrsState.review);
      expect(result.intervalDays, greaterThanOrEqualTo(2));
      expect(result.ease, closeTo(2.45, 0.001));
    });

    test('review -> hard decreases ease by easePenaltyHard (-0.15)', () {
      const state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 10,
        ease: 2.5,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.hard,
        now: now,
        questionUid: 'test_review_hard',
      );

      expect(result.srsState, SrsState.review);
      expect(result.ease, closeTo(2.35, 0.001));
      expect(result.intervalDays, greaterThanOrEqualTo(11));
    });

    test('review -> easy increases ease by easeBonusEasy (+0.15)', () {
      const state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 10,
        ease: 2.5,
      );
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = engine.processAnswer(
        state: state,
        grade: Grade.easy,
        now: now,
        questionUid: 'test_review_easy',
      );

      expect(result.srsState, SrsState.review);
      expect(result.ease, closeTo(2.65, 0.001));
      expect(result.intervalDays, greaterThanOrEqualTo(12));
    });

    test('review -> overdue credit increases effective interval', () {
      final pastDue = DateTime(2023, 1, 1, 12, 0);
      final now = DateTime(2023, 1, 11, 12, 0); // 10 days late

      final state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 10,
        dueAt: pastDue.millisecondsSinceEpoch,
        ease: 2.5,
      );

      final result = engine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test_overdue',
      );

      // effectiveInterval = 10 + 10/2 = 15 -> rawInterval = 15 * 2.5 = 37 or 38
      expect(result.intervalDays, greaterThan(25));
    });

    test('useGentleSteps = true filters relearning sub-day steps', () {
      const gentleEngine = QeSREngine(config: config, useGentleSteps: true);
      const state = ReviewSnapshot(srsState: SrsState.fresh);
      final now = DateTime(2023, 1, 1, 12, 0);

      final result = gentleEngine.processAnswer(
        state: state,
        grade: Grade.good,
        now: now,
        questionUid: 'test_gentle',
      );
      expect(result.srsState, SrsState.learning);
    });

    test('review -> fuzzing handles negative offsets', () {
      final now = DateTime(2023, 1, 1, 12, 0);
      for (var i = 0; i < 50; i++) {
        const state = ReviewSnapshot(
          srsState: SrsState.review,
          intervalDays: 10,
          ease: 2.5,
        );
        engine.processAnswer(
          state: state,
          grade: Grade.good,
          now: now,
          questionUid: 'neg_fuzz_$i',
        );
      }
    });
  });

  group('extra practice (C-14, spec §13.13)', () {
    const engine = QeSREngine(config: SrsConfig());
    final now = DateTime(2023, 1, 1, 12);
    ReviewSnapshot answer(ReviewSnapshot state, Grade grade) => engine
        .processAnswer(state: state, grade: grade, now: now, questionUid: 'q');

    test('correct answers leave a card that is not due where it is', () {
      var state = ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 1,
        repetitions: 1,
        dueAt: dueFrom(now, 1),
      );
      for (var round = 0; round < 5; round++) {
        state = answer(state, round < 2 ? Grade.good : Grade.easy);
      }
      expect(state.intervalDays, 1);
      expect(state.dueAt, dueFrom(now, 1));
      expect(state.ease, 2.5);
      expect(state.repetitions, 1);
      // Still counts towards curing a weak flag (spec §13.8.2).
      expect(state.consecutiveCorrect, 5);
    });

    test("a one-day learning step can't be practised away", () {
      final next = answer(
        ReviewSnapshot(
          srsState: SrsState.learning,
          learningStep: 2,
          dueAt: dueFrom(now, 1),
        ),
        Grade.good,
      );
      expect(next.srsState, SrsState.learning);
      expect(next.dueAt, dueFrom(now, 1));
    });

    test('a wrong answer still brings the card back', () {
      final next = answer(
        ReviewSnapshot(
          srsState: SrsState.review,
          intervalDays: 30,
          dueAt: dueFrom(now, 20),
        ),
        Grade.again,
      );
      expect(next.srsState, SrsState.relearning);
      expect(next.lapses, 1);
      expect(next.dueAt, now.millisecondsSinceEpoch);
    });
  });

  group('GradeDeriver', () {
    const deriver = GradeDeriver(SrsConfig());

    test('incorrect is again', () {
      expect(
        deriver.deriveGrade(
          isCorrect: false,
          responseMs: 1000,
          beforeState: const ReviewSnapshot(srsState: SrsState.fresh),
        ),
        Grade.again,
      );
    });

    test('correct and slow is hard', () {
      expect(
        deriver.deriveGrade(
          isCorrect: true,
          responseMs: 26000,
          beforeState: const ReviewSnapshot(srsState: SrsState.fresh),
        ),
        Grade.hard,
      );
    });

    test('reading a long question is not hesitating (O-02)', () {
      Grade gradeAt(int ms, int textLength) => deriver.deriveGrade(
        isCorrect: true,
        responseMs: ms,
        textLength: textLength,
        beforeState: const ReviewSnapshot(srsState: SrsState.review),
      );

      // 500 characters: 20 s of reading on top of the 25 s.
      expect(gradeAt(45000, 500), Grade.good);
      expect(gradeAt(45001, 500), Grade.hard);
      expect(gradeAt(25000, 200), Grade.good);
      expect(gradeAt(25001, 200), Grade.hard);
    });

    test('correct, fast, and consecutive >= 2 is easy', () {
      expect(
        deriver.deriveGrade(
          isCorrect: true,
          responseMs: 5000,
          beforeState: const ReviewSnapshot(
            srsState: SrsState.review,
            consecutiveCorrect: 2,
          ),
        ),
        Grade.easy,
      );
    });
  });
}
