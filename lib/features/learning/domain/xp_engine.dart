import 'package:qe_edu/features/learning/domain/grade.dart';

class XpEngine {
  /// 13.11.1 Per answer XP calculation
  static int calculateAnswerXp({
    required Grade grade,
    required bool wasNew,
    required bool isWeak,
    required bool isNowCorrect, // Usually equivalent to grade != Grade.again
    required bool isCuringWeakness, // Passed if the logic determines weakness is cured
  }) {
    int xp = 0;
    
    if (grade == Grade.again) {
      xp += 2;
    } else {
      // good, easy, hard
      xp += 10;
      
      if (wasNew) {
        xp += 2;
      }
      
      if (isCuringWeakness) {
        xp += 5;
      }
    }
    
    return xp;
  }

  /// 13.11.2 & 13.11.3 Calculate session total XP
  static int calculateSessionXp({
    required int baseAnswerXpTotal,
    required bool isQueueExhausted,
    required bool isDailyGoalCrossedInSession,
    required int currentStreak,
  }) {
    int total = baseAnswerXpTotal;
    
    if (isQueueExhausted) {
      total += 20;
    }
    
    if (isDailyGoalCrossedInSession) {
      total += 30;
    }
    
    // Multiplier
    double multiplier = 1.0;
    if (currentStreak >= 30) {
      multiplier = 1.2;
    } else if (currentStreak >= 7) {
      multiplier = 1.1;
    }
    
    return (total * multiplier).floor();
  }

  /// 13.11.4 Levels calculation
  /// Level L satisfies: cumulativeXp >= 250 * L * (L-1)
  /// Returns the maximum L that satisfies the condition.
  static int calculateLevel(int cumulativeXp) {
    if (cumulativeXp < 0) return 1;
    int L = 1;
    while (cumulativeXp >= 250 * L * (L - 1)) {
      L++;
    }
    return L - 1; // Return the largest valid L
  }

  /// Helper to get the XP requirement for a specific level
  static int xpForLevel(int L) {
    return 250 * L * (L - 1);
  }
}
