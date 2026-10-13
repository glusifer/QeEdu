import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

/// The one definition of "mastered" (spec §13.9): in review, interval of at
/// least 30 days, at least 4 correct in a row, and not weak. Every screen
/// counts mastery through this function or [masteredWhere].
bool isMastered({
  required String srsState,
  required int intervalDays,
  required int consecutiveCorrect,
  required bool isWeak,
  SrsConfig config = const SrsConfig(),
}) =>
    srsState == SrsState.review.name &&
    intervalDays >= config.masteredMinIntervalDays &&
    consecutiveCorrect >= config.masteredMinConsecutive &&
    !isWeak;

/// [isMastered] for a stored review state.
bool isReviewStateMastered(ReviewState r) => isMastered(
  srsState: r.srsState,
  intervalDays: r.intervalDays,
  consecutiveCorrect: r.consecutiveCorrect,
  isWeak: r.isWeak,
);

/// [isMastered] as a SQL predicate on `review_states`.
Expression<bool> masteredWhere(
  $ReviewStatesTable t, {
  SrsConfig config = const SrsConfig(),
}) =>
    t.srsState.equals(SrsState.review.name) &
    t.intervalDays.isBiggerOrEqualValue(config.masteredMinIntervalDays) &
    t.consecutiveCorrect.isBiggerOrEqualValue(config.masteredMinConsecutive) &
    t.isWeak.equals(false);
