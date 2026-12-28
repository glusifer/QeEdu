import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class GradeDeriver {
  final SrsConfig config;

  const GradeDeriver(this.config);

  /// When a correct answer to a question with [textLength] characters counts
  /// as slow (spec §13.5.2). Reading a long question isn't hesitating, and
  /// every slow answer lowers the card's ease (audit O-02).
  int hesitationMs(int textLength) {
    final extraChars = textLength - config.readingFreeChars;
    if (extraChars <= 0) return config.hesitationThresholdMs;
    return config.hesitationThresholdMs +
        extraChars * 1000 ~/ config.readingCharsPerSecond;
  }

  Grade deriveGrade({
    required bool isCorrect,
    required int responseMs,
    required ReviewSnapshot beforeState,
    int textLength = 0,
  }) {
    if (!isCorrect) {
      return Grade.again;
    }

    if (responseMs > hesitationMs(textLength)) {
      return Grade.hard;
    }

    if (responseMs <= config.fastThresholdMs &&
        beforeState.consecutiveCorrect >= 2) {
      return Grade.easy;
    }

    return Grade.good;
  }
}
