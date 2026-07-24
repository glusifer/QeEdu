import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

void main() {
  group('XpEngine Per Answer XP', () {
    test('correct (good/easy) -> 10', () {
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: false,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        10,
      );
    });

    test('correct (hard) -> 10', () {
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.hard,
          wasNew: false,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        10,
      );
    });

    test('incorrect (again) -> 2', () {
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.again,
          wasNew: false,
          isWeak: false,
          isNowCorrect: false,
          isCuringWeakness: false,
        ),
        2,
      );
    });

    test('bonus: was_new first-ever correct -> 12', () {
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: true,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        12,
      );
    });

    test('bonus: answer that cures a weak flag -> 15', () {
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: false,
          isWeak: true,
          isNowCorrect: true,
          isCuringWeakness: true,
        ),
        15,
      );
    });
  });

  group('XpEngine Per Session XP & Multipliers', () {
    test('no bonuses, 0 streak -> x1.0', () {
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: false,
          isDailyGoalCrossedInSession: false,
          currentStreak: 5,
        ),
        100,
      );
    });

    test('queue exhausted bonus +20', () {
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: false,
          currentStreak: 0,
        ),
        120,
      );
    });

    test('daily goal crossed bonus +30', () {
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: false,
          isDailyGoalCrossedInSession: true,
          currentStreak: 0,
        ),
        130,
      );
    });

    test('streak 7-29 -> x1.1', () {
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: false,
          currentStreak: 7, // 120 * 1.1 = 132
        ),
        132,
      );
    });

    test('streak 30+ -> x1.2', () {
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: false,
          currentStreak: 30, // 120 * 1.2 = 144
        ),
        144,
      );
    });
  });

  group('XpEngine Levels', () {
    test('calculateLevel works up to Level 5', () {
      // L1 = 0
      expect(XpEngine.calculateLevel(0), 1);
      expect(XpEngine.calculateLevel(499), 1);
      // L2 = 500
      expect(XpEngine.calculateLevel(500), 2);
      expect(XpEngine.calculateLevel(1499), 2);
      // L3 = 1500
      expect(XpEngine.calculateLevel(1500), 3);
      // L4 = 3000
      expect(XpEngine.calculateLevel(3000), 4);
      // L5 = 5000
      expect(XpEngine.calculateLevel(5000), 5);
    });
  });
}
