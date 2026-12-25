enum SrsState { fresh, learning, review, relearning }

class SrsConfig {
  final List<int> learningStepsStandard;
  final List<int> learningStepsGentle;
  final int graduatingIntervalDays;
  final int easyGraduateIntervalDays;
  final double startEase;
  final double minEase;
  final double maxEase;
  final double easePenaltyAgain;
  final double easePenaltyHard;
  final double easeBonusEasy;
  final double hardIntervalFactor;
  final double easyBonus;
  final double lapseIntervalFactor;
  final int maxIntervalDays;
  final int hesitationThresholdMs;
  final int fastThresholdMs;

  /// Question text this long is read within [hesitationThresholdMs]; longer
  /// text adds a second per [readingCharsPerSecond] characters.
  final int readingFreeChars;
  final int readingCharsPerSecond;
  final int dailyNewLimit;
  final int sessionSize;
  final int weakInjectionPct;
  final int weakLapseThreshold;
  final int weakAccuracyWindow;
  final double weakAccuracyThreshold;
  final int weakCureStreak;
  final int masteredMinIntervalDays;
  final int masteredMinConsecutive;
  final int sameSessionGapCards;
  final double fuzzPct;
  final int dailyGoalReviews;

  const SrsConfig({
    this.learningStepsStandard = const [
      0,
      10,
      1440,
    ], // 0=sameSession, 10m, 1d (1440m)
    this.learningStepsGentle = const [0, 1440],
    this.graduatingIntervalDays = 1,
    this.easyGraduateIntervalDays = 4,
    this.startEase = 2.50,
    this.minEase = 1.30,
    this.maxEase = 2.80,
    this.easePenaltyAgain = -0.20,
    this.easePenaltyHard = -0.15,
    this.easeBonusEasy = 0.15,
    this.hardIntervalFactor = 1.2,
    this.easyBonus = 1.3,
    this.lapseIntervalFactor = 0.5,
    this.maxIntervalDays = 365,
    this.hesitationThresholdMs = 25000,
    this.fastThresholdMs = 6000,
    this.readingFreeChars = 200,
    this.readingCharsPerSecond = 15,
    this.dailyNewLimit = 15,
    this.sessionSize = 20,
    this.weakInjectionPct = 20,
    this.weakLapseThreshold = 3,
    this.weakAccuracyWindow = 5,
    this.weakAccuracyThreshold = 0.60,
    this.weakCureStreak = 3,
    this.masteredMinIntervalDays = 30,
    this.masteredMinConsecutive = 4,
    this.sameSessionGapCards = 10,
    this.fuzzPct = 0.05,
    this.dailyGoalReviews = 20,
  });
}
