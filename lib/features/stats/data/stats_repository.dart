import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// Repository for all statistics queries (ST-1 through ST-15).
/// All metrics compute on demand via SQL aggregates; only daily_stats is precomputed.
class StatsRepository {
  final QeDatabase db;
  const StatsRepository(this.db);

  // ── ST-1: Reviews today / total ──
  Future<int> getReviewsToday(String dateKey) async {
    final row = await (db.select(db.dailyStats)
          ..where((t) => t.dateKey.equals(dateKey)))
        .getSingleOrNull();
    return row?.reviewsDone ?? 0;
  }

  Future<int> getLifetimeReviews() async {
    final exp = db.dailyStats.reviewsDone.sum();
    final query = db.selectOnly(db.dailyStats)..addColumns([exp]);
    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-2: Accuracy (window days) ──
  Future<double?> getAccuracy(int windowDays) async {
    final cutoff = DateTime.now().subtract(Duration(days: windowDays));
    final cutoffKey =
        '${cutoff.year}-${cutoff.month.toString().padLeft(2, '0')}-${cutoff.day.toString().padLeft(2, '0')}';

    final correctExp = db.dailyStats.correctDone.sum();
    final reviewsExp = db.dailyStats.reviewsDone.sum();

    final query = db.selectOnly(db.dailyStats)
      ..addColumns([correctExp, reviewsExp])
      ..where(db.dailyStats.dateKey.isBiggerOrEqualValue(cutoffKey));

    final result = await query.getSingle();
    final correct = result.read(correctExp) ?? 0;
    final reviews = result.read(reviewsExp) ?? 0;

    if (reviews == 0) return null;
    return correct / reviews;
  }

  // ── ST-4: Streak current / best ──
  Future<int> getStreakCurrent() async {
    final row = await (db.select(db.appMeta)
          ..where((t) => t.key.equals('streak_current')))
        .getSingleOrNull();
    return int.tryParse(row?.value ?? '0') ?? 0;
  }

  Future<int> getStreakBest() async {
    final row = await (db.select(db.appMeta)
          ..where((t) => t.key.equals('streak_best')))
        .getSingleOrNull();
    return int.tryParse(row?.value ?? '0') ?? 0;
  }

  // ── ST-5: Time studied (window days) ──
  Future<int> getTimeStudiedMs(int windowDays) async {
    final cutoff = DateTime.now().subtract(Duration(days: windowDays));
    final cutoffKey =
        '${cutoff.year}-${cutoff.month.toString().padLeft(2, '0')}-${cutoff.day.toString().padLeft(2, '0')}';

    final exp = db.dailyStats.timeMs.sum();
    final query = db.selectOnly(db.dailyStats)
      ..addColumns([exp])
      ..where(db.dailyStats.dateKey.isBiggerOrEqualValue(cutoffKey));

    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-6: Mastered count (interval >= 30 AND consecutiveCorrect >= 4) ──
  Future<int> getMasteredCount() async {
    final exp = db.reviewStates.questionId.count();
    final query = db.selectOnly(db.reviewStates)
      ..addColumns([exp])
      ..where(db.reviewStates.intervalDays.isBiggerOrEqualValue(30) &
          db.reviewStates.consecutiveCorrect.isBiggerOrEqualValue(4) &
          db.reviewStates.isSuspended.equals(false));

    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-7: Weak count ──
  Future<int> getWeakCount() async {
    final exp = db.reviewStates.questionId.count();
    final query = db.selectOnly(db.reviewStates)
      ..addColumns([exp])
      ..where(db.reviewStates.isWeak.equals(true) &
          db.reviewStates.isSuspended.equals(false));

    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-8: Activity chart (last N days) ──
  /// Returns a list of daily stat summaries for the last [days] days.
  Future<List<DailyStatSummary>> getActivityData(int days) async {
    final now = DateTime.now();
    final result = <DailyStatSummary>[];

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      final row = await (db.select(db.dailyStats)
            ..where((t) => t.dateKey.equals(key)))
          .getSingleOrNull();

      result.add(DailyStatSummary(
        dateKey: key,
        reviewsDone: row?.reviewsDone ?? 0,
        goalMet: row?.goalMet ?? false,
        xpEarned: row?.xpEarned ?? 0,
      ));
    }

    return result;
  }

  // ── ST-9: Due forecast (next N days) ──
  /// Returns forecast of due cards per day for the next [days] days.
  Future<List<ForecastDay>> getDueForecast(int days) async {
    final now = DateTime.now();
    final result = <ForecastDay>[];

    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day).add(Duration(days: i));
      final startMs = date.millisecondsSinceEpoch;
      final endMs = date.add(const Duration(days: 1)).millisecondsSinceEpoch - 1;

      final countExp = db.reviewStates.questionId.count();
      final query = db.selectOnly(db.reviewStates)
        ..addColumns([countExp])
        ..where(db.reviewStates.isSuspended.equals(false) &
            db.reviewStates.srsState.isIn(['review', 'learning', 'relearning']));

      if (i == 0) {
        // Day 0 includes overdue (dueAt <= end of today)
        query.where(db.reviewStates.dueAt.isSmallerOrEqualValue(endMs));
      } else {
        // Future days: dueAt within that day
        query.where(db.reviewStates.dueAt.isBiggerOrEqualValue(startMs) &
            db.reviewStates.dueAt.isSmallerOrEqualValue(endMs));
      }

      final row = await query.getSingle();
      final count = row.read(countExp) ?? 0;

      result.add(ForecastDay(
        dateKey:
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        dueCount: count,
      ));
    }

    return result;
  }

  // ── ST-15: XP today ──
  Future<int> getXpToday(String dateKey) async {
    final row = await (db.select(db.dailyStats)
          ..where((t) => t.dateKey.equals(dateKey)))
        .getSingleOrNull();
    return row?.xpEarned ?? 0;
  }

  Future<int> getLifetimeXp() async {
    final exp = db.dailyStats.xpEarned.sum();
    final query = db.selectOnly(db.dailyStats)..addColumns([exp]);
    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }
}

/// Summary of one day's stats for chart rendering.
class DailyStatSummary {
  final String dateKey;
  final int reviewsDone;
  final bool goalMet;
  final int xpEarned;

  const DailyStatSummary({
    required this.dateKey,
    required this.reviewsDone,
    required this.goalMet,
    required this.xpEarned,
  });
}

/// One day of due-count forecast.
class ForecastDay {
  final String dateKey;
  final int dueCount;

  const ForecastDay({required this.dateKey, required this.dueCount});
}
