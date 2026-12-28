import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class ReviewSnapshot {
  final SrsState srsState;
  final int learningStep;
  final double ease;
  final int intervalDays;
  final int? dueAt;
  final int repetitions;
  final int lapses;
  final int consecutiveCorrect;
  final int? intervalBeforeLapse;

  const ReviewSnapshot({
    required this.srsState,
    this.learningStep = 0,
    this.ease = 2.5,
    this.intervalDays = 0,
    this.dueAt,
    this.repetitions = 0,
    this.lapses = 0,
    this.consecutiveCorrect = 0,
    this.intervalBeforeLapse,
  });

  /// Whether this card is due by the end of the logical day of [now]. An
  /// answer before that is extra practice (spec §13.13).
  bool isDue(DateTime now) => dueAt == null || dueAt! < dueFrom(now, 1);

  /// The review interval in effect: none before a card reaches review.
  int get reviewInterval => srsState == SrsState.review ? intervalDays : 0;

  ReviewSnapshot copyWith({
    SrsState? srsState,
    int? learningStep,
    double? ease,
    int? intervalDays,
    int? dueAt,
    int? repetitions,
    int? lapses,
    int? consecutiveCorrect,
    int? intervalBeforeLapse,
  }) {
    return ReviewSnapshot(
      srsState: srsState ?? this.srsState,
      learningStep: learningStep ?? this.learningStep,
      ease: ease ?? this.ease,
      intervalDays: intervalDays ?? this.intervalDays,
      dueAt:
          dueAt ??
          this.dueAt, // Note: dueAt can't be cleared this way, but we always set it on update
      repetitions: repetitions ?? this.repetitions,
      lapses: lapses ?? this.lapses,
      consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
      intervalBeforeLapse: intervalBeforeLapse ?? this.intervalBeforeLapse,
    );
  }
}
