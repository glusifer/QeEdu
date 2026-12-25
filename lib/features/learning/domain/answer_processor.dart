import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/weakness.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

class AnswerOutcome {
  final ReviewSnapshot next;
  final Grade grade;
  final bool newWeak;
  final bool cured;
  final int answerXp;
  final String reviewKind;

  const AnswerOutcome({
    required this.next,
    required this.grade,
    required this.newWeak,
    required this.cured,
    required this.answerXp,
    required this.reviewKind,
  });
}

class AnswerProcessor {
  final SrsConfig config;
  final GradeDeriver gradeDeriver;
  final QeSREngine engine;
  final WeaknessDetector detector;

  AnswerProcessor({
    required this.config,
    required this.gradeDeriver,
    required this.engine,
  }) : detector = WeaknessDetector(config);

  AnswerOutcome processAnswer({
    required Question question,
    required ReviewSnapshot oldSnapshot,
    required bool isCorrect,
    required int responseMs,
    required List<bool> recentAccuracy,
    required DateTime now,
    required bool wasWeak,
    required String argsMode,
  }) {
    final grade = gradeDeriver.deriveGrade(
      isCorrect: isCorrect,
      responseMs: responseMs,
      beforeState: oldSnapshot,
      // The options' JSON adds only a few quotes and commas.
      textLength: question.stem.length + question.optionsJson.length,
    );

    final newSnapshot = engine.processAnswer(
      state: oldSnapshot,
      grade: grade,
      now: now,
      questionUid: question.questionUid,
    );

    final mutableAccuracy = List<bool>.from(recentAccuracy)..add(isCorrect);
    final detectorWeak = detector.isWeak(
      currentState: newSnapshot,
      recentAccuracy: mutableAccuracy,
    );

    bool isNowWeak;
    if (isCorrect && newSnapshot.consecutiveCorrect >= config.weakCureStreak) {
      isNowWeak = false;
    } else if (detectorWeak) {
      isNowWeak = true;
    } else {
      isNowWeak = wasWeak;
    }

    final cured = wasWeak && !isNowWeak && isCorrect;
    final wasNew = oldSnapshot.srsState == SrsState.fresh;

    final answerXp = XpEngine.calculateAnswerXp(
      grade: grade,
      wasNew: wasNew,
      isWeak: wasWeak,
      isNowCorrect: isCorrect,
      isCuringWeakness: cured,
    );

    String reviewKind;
    final isAcquisitionState =
        oldSnapshot.srsState == SrsState.fresh ||
        oldSnapshot.srsState == SrsState.learning ||
        oldSnapshot.srsState == SrsState.relearning;

    if (isAcquisitionState) {
      reviewKind = 'learning';
    } else if (argsMode == 'daily') {
      final isDue =
          oldSnapshot.dueAt != null &&
          oldSnapshot.dueAt! <= now.millisecondsSinceEpoch;
      reviewKind = isDue ? 'scheduled' : 'extra';
    } else {
      reviewKind = 'extra';
    }

    return AnswerOutcome(
      next: newSnapshot,
      grade: grade,
      newWeak: isNowWeak,
      cured: cured,
      answerXp: answerXp,
      reviewKind: reviewKind,
    );
  }
}
