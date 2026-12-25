import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/mastery.dart';

/// Repository for all statistics queries (ST-1 through ST-15).
/// All metrics compute on demand via SQL aggregates; only daily_stats is precomputed.
class StatsRepository {
  final QeDatabase db;
  final Clock clock;
  const StatsRepository(this.db, this.clock);

  // ── ST-1: Reviews today / total ──
  Future<int> getReviewsToday(String dateKey) async {
    final row = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.equals(dateKey))).getSingleOrNull();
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
    final cutoff = clock.now().subtract(Duration(days: windowDays));
    final cutoffKey = dateKey(cutoff);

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
    final row = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
    return int.tryParse(row?.value ?? '0') ?? 0;
  }

  Future<int> getStreakBest() async {
    final row = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('streak_best'))).getSingleOrNull();
    return int.tryParse(row?.value ?? '0') ?? 0;
  }

  // ── ST-5: Time studied (window days) ──
  Future<int> getTimeStudiedMs(int windowDays) async {
    final cutoff = clock.now().subtract(Duration(days: windowDays));
    final cutoffKey = dateKey(cutoff);

    final exp = db.dailyStats.timeMs.sum();
    final query = db.selectOnly(db.dailyStats)
      ..addColumns([exp])
      ..where(db.dailyStats.dateKey.isBiggerOrEqualValue(cutoffKey));

    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  /// Review states of questions their pack still has.
  JoinedSelectStatement<HasResultSet, dynamic> _activeReviewStates() =>
      db.selectOnly(db.reviewStates).join([
        innerJoin(
          db.questions,
          db.questions.id.equalsExp(db.reviewStates.questionId),
          useColumns: false,
        ),
      ])..where(db.questions.isActive.equals(true));

  // ── ST-6: Mastered count (spec §13.9, see mastery.dart) ──
  Future<int> getMasteredCount() async {
    final exp = db.reviewStates.questionId.count();
    final query = _activeReviewStates()
      ..addColumns([exp])
      ..where(
        masteredWhere(db.reviewStates) &
            db.reviewStates.isSuspended.equals(false),
      );

    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-7: Weak count ──
  Future<int> getWeakCount() async {
    final exp = db.reviewStates.questionId.count();
    final query = _activeReviewStates()
      ..addColumns([exp])
      ..where(
        db.reviewStates.isWeak.equals(true) &
            db.reviewStates.isSuspended.equals(false),
      );

    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-8: Activity chart (last N days) ──
  /// Returns a list of daily stat summaries for the last [days] days.
  Future<List<DailyStatSummary>> getActivityData(int days) async {
    final now = clock.now();
    final result = <DailyStatSummary>[];

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = dateKey(date);

      final row = await (db.select(
        db.dailyStats,
      )..where((t) => t.dateKey.equals(key))).getSingleOrNull();

      result.add(
        DailyStatSummary(
          dateKey: key,
          reviewsDone: row?.reviewsDone ?? 0,
          goalMet: row?.goalMet ?? false,
          xpEarned: row?.xpEarned ?? 0,
        ),
      );
    }

    return result;
  }

  // ── ST-9: Due forecast (next N days) ──
  /// Returns forecast of due cards per day for the next [days] days.
  Future<List<ForecastDay>> getDueForecast(int days) async {
    final now = clock.now();
    final result = <ForecastDay>[];

    for (int i = 0; i < days; i++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).add(Duration(days: i));
      final startMs = date.millisecondsSinceEpoch;
      final endMs =
          date.add(const Duration(days: 1)).millisecondsSinceEpoch - 1;

      final countExp = db.reviewStates.questionId.count();
      final query = _activeReviewStates()
        ..addColumns([countExp])
        ..where(
          db.reviewStates.isSuspended.equals(false) &
              db.reviewStates.srsState.isIn([
                'review',
                'learning',
                'relearning',
              ]),
        );

      if (i == 0) {
        // Day 0 includes overdue (dueAt <= end of today)
        query.where(db.reviewStates.dueAt.isSmallerOrEqualValue(endMs));
      } else {
        // Future days: dueAt within that day
        query.where(
          db.reviewStates.dueAt.isBiggerOrEqualValue(startMs) &
              db.reviewStates.dueAt.isSmallerOrEqualValue(endMs),
        );
      }

      final row = await query.getSingle();
      final count = row.read(countExp) ?? 0;

      result.add(ForecastDay(dateKey: dateKey(date), dueCount: count));
    }

    return result;
  }

  // ── ST-15: XP today ──
  Future<int> getXpToday(String dateKey) async {
    final row = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.equals(dateKey))).getSingleOrNull();
    return row?.xpEarned ?? 0;
  }

  Future<int> getLifetimeXp() async {
    final exp = db.dailyStats.xpEarned.sum();
    final query = db.selectOnly(db.dailyStats)..addColumns([exp]);
    final result = await query.getSingle();
    return result.read(exp) ?? 0;
  }

  // ── ST-3: Retention rate (mature / young) over window ──
  /// Returns mature (interval >= 7d) and young (< 7d) retention rates.
  Future<RetentionData> getRetention(int windowDays) async {
    final cutoffMs = clock
        .now()
        .subtract(Duration(days: windowDays))
        .millisecondsSinceEpoch;

    // Mature retention
    final matureTotalExp = db.reviewLog.id.count();
    final matureCorrectExp = db.reviewLog.wasCorrect.cast<int>().sum();

    final matureRow =
        await (db.selectOnly(db.reviewLog)
              ..addColumns([matureTotalExp, matureCorrectExp])
              ..where(
                db.reviewLog.reviewedAt.isBiggerOrEqualValue(cutoffMs) &
                    db.reviewLog.reviewKind.equals('scheduled') &
                    db.reviewLog.intervalBefore.isBiggerOrEqualValue(7),
              ))
            .getSingle();

    final matureTotal = matureRow.read(matureTotalExp) ?? 0;
    final matureCorrect = matureRow.read(matureCorrectExp) ?? 0;

    // Young retention
    final youngTotalExp = db.reviewLog.id.count();
    final youngCorrectExp = db.reviewLog.wasCorrect.cast<int>().sum();

    final youngRow =
        await (db.selectOnly(db.reviewLog)
              ..addColumns([youngTotalExp, youngCorrectExp])
              ..where(
                db.reviewLog.reviewedAt.isBiggerOrEqualValue(cutoffMs) &
                    db.reviewLog.reviewKind.equals('scheduled') &
                    db.reviewLog.intervalBefore.isSmallerThanValue(7),
              ))
            .getSingle();

    final youngTotal = youngRow.read(youngTotalExp) ?? 0;
    final youngCorrect = youngRow.read(youngCorrectExp) ?? 0;

    return RetentionData(
      matureRate: matureTotal > 0 ? matureCorrect / matureTotal : null,
      matureCount: matureTotal,
      youngRate: youngTotal > 0 ? youngCorrect / youngTotal : null,
      youngCount: youngTotal,
    );
  }

  // ── ST-10: Topic accuracy (90 day window, min 5 reviews) ──
  Future<List<TopicAccuracy>> getTopicAccuracy() async {
    final cutoffMs = clock
        .now()
        .subtract(const Duration(days: 90))
        .millisecondsSinceEpoch;

    final totalExp = db.reviewLog.id.count();
    final correctExp = db.reviewLog.wasCorrect.cast<int>().sum();

    final query = db.selectOnly(db.reviewLog)
      ..addColumns([db.topics.id, db.topics.name, totalExp, correctExp])
      ..join([
        innerJoin(
          db.questions,
          db.questions.id.equalsExp(db.reviewLog.questionId),
        ),
        innerJoin(db.topics, db.topics.id.equalsExp(db.questions.topicId)),
      ])
      ..where(db.reviewLog.reviewedAt.isBiggerOrEqualValue(cutoffMs))
      ..where(db.questions.isActive.equals(true))
      ..groupBy([db.topics.id, db.topics.name]);

    final rows = await query.get();

    final results = <TopicAccuracy>[];
    for (final row in rows) {
      final total = row.read(totalExp) ?? 0;
      if (total < 5) continue;

      final correct = row.read(correctExp) ?? 0;
      final topicId = row.read(db.topics.id)!;
      final topicName = row.read(db.topics.name)!;

      results.add(
        TopicAccuracy(
          topicId: topicId,
          topicName: topicName,
          accuracy: correct / total,
          reviewCount: total,
          weakCount: 0,
        ),
      );
    }

    // Sort ascending by accuracy (weakest first)
    results.sort((a, b) => a.accuracy.compareTo(b.accuracy));
    return results;
  }

  // ── ST-11: Learning velocity (mastered per ISO week) ──
  Future<List<WeeklyVelocity>> getLearningVelocity(int weeks) async {
    final cutoffMs = clock
        .now()
        .subtract(Duration(days: weeks * 7))
        .millisecondsSinceEpoch;

    final minReviewedAtExp = db.reviewLog.reviewedAt.min();
    final query = db.selectOnly(db.reviewLog)
      ..addColumns([db.reviewLog.questionId, minReviewedAtExp])
      ..where(
        db.reviewLog.reviewedAt.isBiggerOrEqualValue(cutoffMs) &
            db.reviewLog.intervalBefore.isSmallerThanValue(30) &
            db.reviewLog.intervalAfter.isBiggerOrEqualValue(30),
      )
      ..groupBy([db.reviewLog.questionId]);

    final rows = await query.get();

    // Group by ISO week
    final Map<String, int> weekCounts = {};
    for (final row in rows) {
      final ms = row.read(minReviewedAtExp)!;
      final date = DateTime.fromMillisecondsSinceEpoch(ms);
      final weekKey = _isoWeekKey(date);
      weekCounts[weekKey] = (weekCounts[weekKey] ?? 0) + 1;
    }

    final sorted = weekCounts.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return sorted
        .map((e) => WeeklyVelocity(weekKey: e.key, count: e.value))
        .toList();
  }

  // ── ST-12: New cards/day (30 days) ──
  Future<List<DailyStatSummary>> getNewPerDay(int days) async {
    final now = clock.now();
    final result = <DailyStatSummary>[];

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = dateKey(date);

      final row = await (db.select(
        db.dailyStats,
      )..where((t) => t.dateKey.equals(key))).getSingleOrNull();

      result.add(
        DailyStatSummary(
          dateKey: key,
          reviewsDone:
              row?.newSeen ?? 0, // reusing reviewsDone field for newSeen
          goalMet: row?.goalMet ?? false,
          xpEarned: row?.xpEarned ?? 0,
        ),
      );
    }

    return result;
  }

  // ── ST-13: Heatmap (26 weeks = 182 days) ──
  Future<List<HeatmapDay>> getHeatmapData() async {
    final now = clock.now();
    final result = <HeatmapDay>[];

    for (int i = 181; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = dateKey(date);

      final row = await (db.select(
        db.dailyStats,
      )..where((t) => t.dateKey.equals(key))).getSingleOrNull();

      result.add(
        HeatmapDay(
          dateKey: key,
          weekday: date.weekday,
          reviewsDone: row?.reviewsDone ?? 0,
        ),
      );
    }

    return result;
  }

  String _isoWeekKey(DateTime date) {
    // Simple ISO week approximation
    final jan1 = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(jan1).inDays + 1;
    final weekNumber = ((dayOfYear - date.weekday + 10) / 7).floor();
    return '${date.year}-W${weekNumber.toString().padLeft(2, '0')}';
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

/// Retention data with mature/young split.
class RetentionData {
  final double? matureRate;
  final int matureCount;
  final double? youngRate;
  final int youngCount;

  const RetentionData({
    this.matureRate,
    required this.matureCount,
    this.youngRate,
    required this.youngCount,
  });
}

/// Per-topic accuracy stats.
class TopicAccuracy {
  final int topicId;
  final String topicName;
  final double accuracy;
  final int reviewCount;
  final int weakCount;

  const TopicAccuracy({
    required this.topicId,
    required this.topicName,
    required this.accuracy,
    required this.reviewCount,
    required this.weakCount,
  });
}

/// Weekly learning velocity.
class WeeklyVelocity {
  final String weekKey;
  final int count;

  const WeeklyVelocity({required this.weekKey, required this.count});
}

/// One day of heatmap data.
class HeatmapDay {
  final String dateKey;
  final int weekday;
  final int reviewsDone;

  const HeatmapDay({
    required this.dateKey,
    required this.weekday,
    required this.reviewsDone,
  });

  /// Returns intensity bucket 0-4 per §14.3 ST-13.
  int get intensityBucket {
    if (reviewsDone == 0) return 0;
    if (reviewsDone < 10) return 1;
    if (reviewsDone < 20) return 2;
    if (reviewsDone < 40) return 3;
    return 4;
  }
}
