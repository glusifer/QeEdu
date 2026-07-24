import 'package:flutter_test/flutter_test.dart';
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

    test('review -> again enters relearning', () {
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
