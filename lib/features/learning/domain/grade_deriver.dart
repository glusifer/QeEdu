import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';

class GradeDeriver {
  final SrsConfig config;

  const GradeDeriver(this.config);

  Grade deriveGrade({
    required bool isCorrect,
    required int responseMs,
    required ReviewSnapshot beforeState,
  }) {
    if (!isCorrect) {
      return Grade.again;
    }

    if (responseMs > config.hesitationThresholdMs) {
      return Grade.hard;
    }

    if (responseMs <= config.fastThresholdMs &&
        beforeState.consecutiveCorrect >= 2) {
      return Grade.easy;
    }

    return Grade.good;
  }
}
