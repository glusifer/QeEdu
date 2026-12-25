import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/fnv_hash.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class QeSREngine {
  final SrsConfig config;
  final bool useGentleSteps;

  const QeSREngine({required this.config, this.useGentleSteps = false});

  ReviewSnapshot processAnswer({
    required ReviewSnapshot state,
    required Grade grade,
    required DateTime now,
    required String questionUid,
  }) {
    final isCorrect = grade != Grade.again;

    // Create base copy with updated basic stats
    var next = state.copyWith(
      consecutiveCorrect: isCorrect ? state.consecutiveCorrect + 1 : 0,
    );

    // Extra practice (spec §13.13): the gap this card is scheduled for hasn't
    // passed, so a correct answer says nothing about the next one. A wrong
    // answer does, and brings the card back.
    if (isCorrect && !_isDueToday(state, now)) return next;

    if (next.srsState == SrsState.fresh) {
      next = next.copyWith(
        srsState: SrsState.learning,
        learningStep: 0,
        ease: config.startEase,
      );
    }

    if (next.srsState == SrsState.learning ||
        next.srsState == SrsState.relearning) {
      return _processLearningPhase(
        state: next,
        grade: grade,
        now: now,
        isRelearning: next.srsState == SrsState.relearning,
      );
    } else {
      return _processReviewPhase(
        state: next,
        grade: grade,
        now: now,
        questionUid: questionUid,
      );
    }
  }

  bool _isDueToday(ReviewSnapshot state, DateTime now) =>
      state.dueAt == null || state.dueAt! < dueFrom(now, 1);

  ReviewSnapshot _processLearningPhase({
    required ReviewSnapshot state,
    required Grade grade,
    required DateTime now,
    required bool isRelearning,
  }) {
    final steps = _getSteps(isRelearning);

    if (grade == Grade.again) {
      return state.copyWith(
        learningStep: 0,
        dueAt: now.millisecondsSinceEpoch, // Ready soon in same session
      );
    }

    // A card can hold a step the current preset doesn't have, after a switch
    // from Standard to Gentle steps (audit C-08): it counts as the last one.
    final step = state.learningStep.clamp(0, steps.length - 1);

    if (grade == Grade.hard) {
      // Repeat current step
      return state.copyWith(
        learningStep: step,
        dueAt: _stepDueAt(steps[step], now),
      );
    }

    if (grade == Grade.good) {
      final nextStep = step + 1;
      if (nextStep < steps.length) {
        // More steps remain
        return state.copyWith(
          learningStep: nextStep,
          dueAt: _stepDueAt(steps[nextStep], now),
        );
      } else {
        // Graduate. intervalBeforeLapse isn't persisted between answers, but
        // intervalDays stays untouched during relearning (spec §13.5), so it
        // holds the same value.
        final rawInterval = isRelearning
            ? _round(
                (state.intervalBeforeLapse ?? state.intervalDays) *
                    config.lapseIntervalFactor,
              )
            : config.graduatingIntervalDays;

        final interval = rawInterval.clamp(1, config.maxIntervalDays).toInt();

        return state.copyWith(
          srsState: SrsState.review,
          intervalDays: interval,
          repetitions: isRelearning ? state.repetitions + 1 : 1,
          dueAt: dueFrom(now, interval),
        );
      }
    }

    if (grade == Grade.easy) {
      // Graduate immediately
      final rawInterval = isRelearning
          ? _round(
              (state.intervalBeforeLapse ?? state.intervalDays) *
                  config.lapseIntervalFactor,
            )
          : config.easyGraduateIntervalDays;

      // Min 2 days for relearning easy graduation per spec implies we should at least check this
      final minInterval = isRelearning ? 2 : 1;
      final interval = rawInterval
          .clamp(minInterval, config.maxIntervalDays)
          .toInt();

      final ease = (state.ease + config.easeBonusEasy).clamp(
        config.minEase,
        config.maxEase,
      );

      return state.copyWith(
        srsState: SrsState.review,
        intervalDays: interval,
        repetitions: isRelearning ? state.repetitions + 1 : 1,
        ease: ease,
        dueAt: dueFrom(now, interval),
      );
    }

    return state;
  }

  ReviewSnapshot _processReviewPhase({
    required ReviewSnapshot state,
    required Grade grade,
    required DateTime now,
    required String questionUid,
  }) {
    if (grade == Grade.again) {
      // Enter relearning & apply SM-2 lapse ease penalty (EF -0.20, clamped [minEase, maxEase])
      final ease = (state.ease + config.easePenaltyAgain).clamp(
        config.minEase,
        config.maxEase,
      );
      return state.copyWith(
        srsState: SrsState.relearning,
        learningStep: 0,
        ease: ease,
        lapses: state.lapses + 1,
        repetitions: 0,
        consecutiveCorrect: 0,
        intervalBeforeLapse: state.intervalDays,
        dueAt: now.millisecondsSinceEpoch,
      );
    }

    // Overdue credit
    int effectiveInterval = state.intervalDays;
    if (state.dueAt != null) {
      final dueDateTime = DateTime.fromMillisecondsSinceEpoch(state.dueAt!);
      final lateDays = _daysBetween(dueDateTime, now).clamp(0, 9999);
      if (lateDays > 0) {
        effectiveInterval += (lateDays / 2).floor();
      }
    }

    double ease = state.ease;
    int rawInterval = effectiveInterval;

    if (grade == Grade.hard) {
      ease += config.easePenaltyHard;
      rawInterval = _max(
        state.intervalDays + 1,
        _round(effectiveInterval * config.hardIntervalFactor),
      );
    } else if (grade == Grade.good) {
      // No ease change
      rawInterval = _max(
        state.intervalDays + 1,
        _round(effectiveInterval * ease),
      );
    } else if (grade == Grade.easy) {
      ease += config.easeBonusEasy;
      rawInterval = _max(
        state.intervalDays + 2,
        _round(effectiveInterval * ease * config.easyBonus),
      );
    }

    ease = ease.clamp(config.minEase, config.maxEase);

    // Fuzz
    int fuzzedInterval = rawInterval;
    if (rawInterval >= 3) {
      final hash = fnv1a32('$questionUid|$rawInterval');
      final f = ((hash % 2001) - 1000) / 1000.0;
      fuzzedInterval = rawInterval + _round(rawInterval * config.fuzzPct * f);
    }

    final interval = fuzzedInterval.clamp(1, config.maxIntervalDays).toInt();

    return state.copyWith(
      ease: ease,
      intervalDays: interval,
      repetitions: state.repetitions + 1,
      dueAt: dueFrom(now, interval),
    );
  }

  /// Day-long steps fall due at the start of a day, like review intervals.
  int _stepDueAt(int minutes, DateTime now) => minutes >= 1440
      ? dueFrom(now, minutes ~/ 1440)
      : now.millisecondsSinceEpoch + minutes * 60 * 1000;

  List<int> _getSteps(bool isRelearning) {
    final preset = useGentleSteps
        ? config.learningStepsGentle
        : config.learningStepsStandard;
    if (isRelearning) {
      // Relearning uses only sub-day steps
      return preset.where((m) => m < 1440).toList();
    }
    return preset;
  }

  int _round(double value) {
    // Half away from zero
    if (value >= 0) {
      return (value + 0.5).floor();
    } else {
      return (value - 0.5).ceil();
    }
  }

  int _max(int a, int b) => a > b ? a : b;

  int _daysBetween(DateTime from, DateTime to) {
    final fromDay = DateTime(from.year, from.month, from.day);
    final toDay = DateTime(to.year, to.month, to.day);
    return toDay.difference(fromDay).inDays;
  }
}
