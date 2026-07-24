import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class WeaknessDetector {
  final SrsConfig config;

  const WeaknessDetector(this.config);

  bool isWeak({
    required ReviewSnapshot currentState,
    required List<bool> recentAccuracy, // e.g., last 5 reviews
  }) {
    if (currentState.lapses >= config.weakLapseThreshold) {
      return true;
    }

    if (recentAccuracy.length == config.weakAccuracyWindow) {
      final correctCount = recentAccuracy
          .where((isCorrect) => isCorrect)
          .length;
      final accuracy = correctCount / recentAccuracy.length;
      if (accuracy < config.weakAccuracyThreshold) {
        return true;
      }
    }

    return false;
  }

  bool isMastered({required ReviewSnapshot currentState}) {
    if (currentState.srsState != SrsState.review) return false;

    return currentState.intervalDays >= config.masteredMinIntervalDays &&
        currentState.consecutiveCorrect >= config.masteredMinConsecutive;
  }
}
