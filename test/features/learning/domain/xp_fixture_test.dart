import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

void main() {
  group('XpEngine Answer XP', () {
    test('again grade gives 2 XP', () {
      final xp = XpEngine.calculateAnswerXp(
        grade: Grade.again,
        wasNew: false,
        isWeak: false,
        isNowCorrect: false,
        isCuringWeakness: false,
      );
      expect(xp, 2);
    });

    test('good grade on regular review gives 10 XP', () {
      final xp = XpEngine.calculateAnswerXp(
        grade: Grade.good,
        wasNew: false,
        isWeak: false,
        isNowCorrect: true,
        isCuringWeakness: false,
      );
      expect(xp, 10);
    });

    test('new card answered correctly gives 12 XP (10 + 2)', () {
      final xp = XpEngine.calculateAnswerXp(
        grade: Grade.good,
        wasNew: true,
        isWeak: false,
        isNowCorrect: true,
        isCuringWeakness: false,
      );
      expect(xp, 12);
    });

    test('curing weakness gives 15 XP (10 + 5)', () {
      final xp = XpEngine.calculateAnswerXp(
        grade: Grade.good,
        wasNew: false,
        isWeak: true,
        isNowCorrect: true,
        isCuringWeakness: true,
      );
      expect(xp, 15);
    });
  });

  group('XpEngine Session XP', () {
    test('base XP with no bonuses', () {
      final xp = XpEngine.calculateSessionXp(
        baseAnswerXpTotal: 100,
        isQueueExhausted: false,
        isDailyGoalCrossedInSession: false,
        currentStreak: 1,
      );
      expect(xp, 100);
    });

    test('queue exhausted bonus gives +20', () {
      final xp = XpEngine.calculateSessionXp(
        baseAnswerXpTotal: 100,
        isQueueExhausted: true,
        isDailyGoalCrossedInSession: false,
        currentStreak: 1,
      );
      expect(xp, 120);
    });

    test('daily goal bonus gives +30', () {
      final xp = XpEngine.calculateSessionXp(
        baseAnswerXpTotal: 100,
        isQueueExhausted: false,
        isDailyGoalCrossedInSession: true,
        currentStreak: 1,
      );
      expect(xp, 130);
    });

    test('7-day streak gives 1.1x multiplier', () {
      final xp = XpEngine.calculateSessionXp(
        baseAnswerXpTotal: 100,
        isQueueExhausted: false,
        isDailyGoalCrossedInSession: false,
        currentStreak: 7,
      );
      expect(xp, 110);
    });

    test('30-day streak gives 1.2x multiplier and stacks with bonuses', () {
      final xp = XpEngine.calculateSessionXp(
        baseAnswerXpTotal: 100,
        isQueueExhausted: true, // +20
        isDailyGoalCrossedInSession: true, // +30
        currentStreak: 30, // 1.2x on 150 = 180
      );
      expect(xp, 180);
    });
  });

  group('XpEngine Level Calculation', () {
    test('Level 1 at 0 XP', () {
      expect(XpEngine.calculateLevel(0), 1);
    });

    test('Level 2 at 500 XP', () {
      // 250 * 2 * 1 = 500
      expect(XpEngine.calculateLevel(500), 2);
    });

    test('Level 3 at 1500 XP', () {
      // 250 * 3 * 2 = 1500
      expect(XpEngine.calculateLevel(1500), 3);
    });
    
    test('Level stays at 2 for 1499 XP', () {
      expect(XpEngine.calculateLevel(1499), 2);
    });
  });
}
