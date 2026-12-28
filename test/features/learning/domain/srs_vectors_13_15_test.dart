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
    String uid = 'q',
  }) => engine.processAnswer(
    state: state,
    grade: deriver.deriveGrade(
      isCorrect: correct,
      responseMs: seconds * 1000,
      beforeState: state,
    ),
    now: at ?? now,
    questionUid: uid,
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

  test('the ease is capped before it stretches an easy interval (§13.6.3)', () {
    // Quick answers count as easy after a few right ones.
    final practised = review(50, ease: 2.8).copyWith(consecutiveCorrect: 3);
    // 50 days × 2.80 × 1.3, not × 2.95 × 1.3.
    for (var i = 0; i < 20; i++) {
      final card = answer(practised, seconds: 2, uid: 'q$i');
      expect(card.ease, 2.8);
      expect(card.intervalDays, closeTo(182, 182 * config.fuzzPct + 1));
    }
  });

  test('relearned cards do not all come back on the same day (§13.6.3)', () {
    final intervals = {
      for (var i = 0; i < 20; i++)
        answer(
          answer(answer(review(200), correct: false, uid: 'q$i'), uid: 'q$i'),
          at: now.add(const Duration(minutes: 10)),
          uid: 'q$i',
        ).intervalDays,
    };
    expect(intervals.length, greaterThan(5));
    expect(intervals, everyElement(closeTo(100, 5)));
  });

  test('a day late lasts until 04:00, not midnight (§13.7.0)', () {
    // Two days late would add a day to the interval before it is multiplied.
    final onTime = answer(review(20)).intervalDays;
    final afterMidnight = DateTime(2026, 3, 12, 2);
    expect(answer(review(20), at: afterMidnight).intervalDays, onTime);
  });
}
