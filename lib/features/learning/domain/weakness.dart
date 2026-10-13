import 'package:qe_edu/features/learning/domain/mastery.dart' as mastery;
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

  bool isMastered({
    required ReviewSnapshot currentState,
    bool isWeak = false,
  }) => mastery.isMastered(
    srsState: currentState.srsState.name,
    intervalDays: currentState.intervalDays,
    consecutiveCorrect: currentState.consecutiveCorrect,
    isWeak: isWeak,
    config: config,
  );
}
