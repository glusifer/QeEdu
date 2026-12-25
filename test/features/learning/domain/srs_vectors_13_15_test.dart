import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/weakness.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

/// The worked examples of docs/algorithm.md §13.15. Example 10 (the goal
/// bonus) needs the database: see session_writer_test.dart.
void main() {
  const config = SrsConfig();
  const engine = QeSREngine(config: config);
  const deriver = GradeDeriver(config);
  final now = DateTime(2026, 3, 10, 12);

  /// Answers [state] after [seconds], graded the way the app grades.
  ReviewSnapshot answer(
    ReviewSnapshot state, {
    bool correct = true,
    int seconds = 9,
    DateTime? at,
  }) => engine.processAnswer(
    state: state,
    grade: deriver.deriveGrade(
      isCorrect: correct,
      responseMs: seconds * 1000,
      beforeState: state,
    ),
    now: at ?? now,
    questionUid: 'q',
  );

  ReviewSnapshot review(int interval, {double ease = 2.5, int daysLate = 0}) =>
      ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: interval,
        ease: ease,
        dueAt: dueFrom(now, -daysLate),
      );

  test('1. a fresh question graduates after the standard steps', () {
    var card = answer(
      const ReviewSnapshot(srsState: SrsState.fresh),
      seconds: 12,
    );
    expect((card.srsState, card.learningStep), (SrsState.learning, 1));
    expect(
      card.dueAt,
      now.add(const Duration(minutes: 10)).millisecondsSinceEpoch,
    );

    card = answer(card, at: now.add(const Duration(minutes: 11)));
    expect((card.srsState, card.learningStep), (SrsState.learning, 2));
    expect(card.dueAt, dueFrom(now, 1));

    card = answer(card, at: now.add(const Duration(days: 1)));
    expect((card.srsState, card.intervalDays), (SrsState.review, 1));
    expect(card.ease, 2.5);
    expect(card.dueAt, dueFrom(now, 2));
  });

  test('2. good multiplies the interval by the ease', () {
    final card = answer(review(10));
    expect(card.ease, 2.5);
    expect(card.intervalDays, closeTo(25, 1));
    expect(card.dueAt, dueFrom(now, card.intervalDays));
  });

  test('3. a lapse halves the interval after relearning', () {
    var card = answer(review(25), correct: false);
    expect((card.srsState, card.lapses), (SrsState.relearning, 1));
    expect(card.ease, closeTo(2.3, 1e-9));

    card = answer(card);
    expect((card.srsState, card.learningStep), (SrsState.relearning, 1));
    card = answer(card, at: now.add(const Duration(minutes: 10)));
    expect((card.srsState, card.intervalDays), (SrsState.review, 13));
    expect(card.dueAt, dueFrom(now, 13));
  });

  test('4. a slow correct answer grows slowly and lowers the ease', () {
    final card = answer(review(4, ease: 1.9), seconds: 30);
    expect(card.ease, closeTo(1.75, 1e-9));
    expect(card.intervalDays, 5);
  });

  test('5. three lapses make a question weak despite good accuracy', () {
    bool weak(int lapses) => const WeaknessDetector(config).isWeak(
      currentState: ReviewSnapshot(srsState: SrsState.review, lapses: lapses),
      recentAccuracy: const [true, true, false, true, true],
    );
    expect(weak(2), isFalse);
    expect(weak(3), isTrue);
  });

  test('6. curing a weak question earns 5 more XP', () {
    int xp({required bool cures}) => XpEngine.calculateAnswerXp(
      grade: Grade.good,
      wasNew: false,
      isWeak: true,
      isNowCorrect: true,
      isCuringWeakness: cures,
    );
    expect(config.weakCureStreak, 3);
    expect(xp(cures: true) - xp(cures: false), 5);
  });

  test('7. half of the overdue days count towards the interval', () {
    expect(
      answer(review(20, daysLate: 10)).intervalDays,
      closeTo(25 * 2.5, 25 * 2.5 * config.fuzzPct + 1),
    );
  });

  test('8. a first answer is never easy', () {
    expect(
      deriver.deriveGrade(
        isCorrect: true,
        responseMs: 4000,
        beforeState: const ReviewSnapshot(srsState: SrsState.fresh),
      ),
      Grade.good,
    );
  });

  test('9. a partly right multi-answer is wrong and earns 2 XP', () {
    final grade = deriver.deriveGrade(
      isCorrect: false,
      responseMs: 9000,
      beforeState: review(5),
    );
    expect(grade, Grade.again);
    expect(
      XpEngine.calculateAnswerXp(
        grade: grade,
        wasNew: false,
        isWeak: false,
        isNowCorrect: false,
        isCuringWeakness: false,
      ),
      2,
    );
  });
}
