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

  /// The last [days] logical days, oldest first, today last. They start at
  /// 04:00, like everything the study engine counts.
  List<DateTime> _lastDays(int days) {
    final today = logicalDayStart(clock.now());
    return [
      for (var i = days - 1; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
  }

  String _firstKey(int days) => calendarDateKey(_lastDays(days).first);

  /// When the first of the last [days] logical days started.
  int _firstMs(int days) => dueFrom(clock.now(), 1 - days);

  /// Each of the last [days] days with its row, if there was any activity.
  Future<List<(DateTime, DailyStat?)>> _dailyRows(int days) async {
    final rows = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.isBiggerOrEqualValue(_firstKey(days)))).get();
    final byKey = {for (final row in rows) row.dateKey: row};
    return [
      for (final day in _lastDays(days)) (day, byKey[calendarDateKey(day)]),
    ];
  }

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
    final correctExp = db.dailyStats.correctDone.sum();
    final reviewsExp = db.dailyStats.reviewsDone.sum();

    final query = db.selectOnly(db.dailyStats)
      ..addColumns([correctExp, reviewsExp])
      ..where(
        db.dailyStats.dateKey.isBiggerOrEqualValue(_firstKey(windowDays)),
      );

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
    final exp = db.dailyStats.timeMs.sum();
    final query = db.selectOnly(db.dailyStats)
      ..addColumns([exp])
      ..where(
        db.dailyStats.dateKey.isBiggerOrEqualValue(_firstKey(windowDays)),
      );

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
  Future<List<DailyStatSummary>> getActivityData(int days) async => [
    for (final (day, row) in await _dailyRows(days))
      DailyStatSummary(
        dateKey: calendarDateKey(day),
        reviewsDone: row?.reviewsDone ?? 0,
        goalMet: row?.goalMet ?? false,
        xpEarned: row?.xpEarned ?? 0,
      ),
  ];

  // ── ST-9: Due forecast (next N days) ──
  /// Returns forecast of due cards per day for the next [days] days. Today
  /// includes everything overdue, so it matches the number on Home.
  Future<List<ForecastDay>> getDueForecast(int days) async {
    final now = clock.now();
    final today = logicalDayStart(now);
    final countExp = db.reviewStates.questionId.count();
    final rows =
        await (_activeReviewStates()
              ..addColumns([db.reviewStates.dueAt, countExp])
              ..where(
                db.reviewStates.isSuspended.equals(false) &
                    db.reviewStates.srsState.equals('fresh').not() &
                    db.reviewStates.dueAt.isSmallerThanValue(
                      dueFrom(now, days),
                    ),
              )
              ..groupBy([db.reviewStates.dueAt]))
            .get();

    final counts = List.filled(days, 0);
    for (final row in rows) {
      final dueAt = row.read(db.reviewStates.dueAt)!;
      var day = 0;
      while (dueAt >= dueFrom(now, day + 1)) {
        day++;
      }
      counts[day] += row.read(countExp)!;
    }
    return [
      for (final (i, count) in counts.indexed)
        ForecastDay(
          dateKey: calendarDateKey(
            DateTime(today.year, today.month, today.day + i),
          ),
          dueCount: count,
        ),
    ];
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
    final cutoffMs = _firstMs(windowDays);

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
    final cutoffMs = _firstMs(90);

    final totalExp = db.reviewLog.id.count();
    final correctExp = db.reviewLog.wasCorrect.cast<int>().sum();

    final query = db.selectOnly(db.reviewLog)
      ..addColumns([
        db.topics.id,
        db.topics.name,
        db.packs.id,
        db.packs.title,
        totalExp,
        correctExp,
      ])
      ..join([
        innerJoin(
          db.questions,
          db.questions.id.equalsExp(db.reviewLog.questionId),
        ),
        innerJoin(db.topics, db.topics.id.equalsExp(db.questions.topicId)),
        innerJoin(db.packs, db.packs.id.equalsExp(db.topics.packId)),
      ])
      ..where(db.reviewLog.reviewedAt.isBiggerOrEqualValue(cutoffMs))
      ..where(db.questions.isActive.equals(true))
      ..groupBy([db.topics.id]);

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
          packId: row.read(db.packs.id)!,
          packTitle: row.read(db.packs.title)!,
          accuracy: correct / total,
          reviewCount: total,
        ),
      );
    }

    // Sort ascending by accuracy (weakest first)
    results.sort((a, b) => a.accuracy.compareTo(b.accuracy));
    return results;
  }

  // ── ST-11: Learning velocity (mastered per ISO week) ──
  /// Questions that reached the mastery interval in each of the last [weeks]
  /// weeks, oldest first. Empty when there were none at all.
  Future<List<WeeklyVelocity>> getLearningVelocity(int weeks) async {
    final today = logicalDayStart(clock.now());
    // Back to the Monday that starts the first week.
    final sinceMonday = today.weekday - 1 + (weeks - 1) * 7;
    final minReviewedAtExp = db.reviewLog.reviewedAt.min();
    final query = db.selectOnly(db.reviewLog)
      ..addColumns([db.reviewLog.questionId, minReviewedAtExp])
      ..where(
        db.reviewLog.reviewedAt.isBiggerOrEqualValue(
              _firstMs(sinceMonday + 1),
            ) &
            db.reviewLog.intervalBefore.isSmallerThanValue(30) &
            db.reviewLog.intervalAfter.isBiggerOrEqualValue(30),
      )
      ..groupBy([db.reviewLog.questionId]);

    final rows = await query.get();
    if (rows.isEmpty) return const [];

    final mondays = [
      for (var week = 0; week < weeks; week++)
        DateTime(today.year, today.month, today.day - sinceMonday + week * 7),
    ];
    final counts = {for (final monday in mondays) isoWeekKey(monday): 0};
    for (final row in rows) {
      final at = DateTime.fromMillisecondsSinceEpoch(
        row.read(minReviewedAtExp)!,
      );
      counts.update(isoWeekKey(logicalDayStart(at)), (n) => n + 1);
    }
    return [
      for (final monday in mondays)
        WeeklyVelocity(monday: monday, count: counts[isoWeekKey(monday)]!),
    ];
  }

  // ── ST-12: New cards/day (30 days) ──
  Future<List<DailyStatSummary>> getNewPerDay(int days) async => [
    for (final (day, row) in await _dailyRows(days))
      DailyStatSummary(
        dateKey: calendarDateKey(day),
        reviewsDone: row?.newSeen ?? 0, // reusing reviewsDone field for newSeen
        goalMet: row?.goalMet ?? false,
        xpEarned: row?.xpEarned ?? 0,
      ),
  ];

  // ── ST-13: Heatmap (26 weeks = 182 days) ──
  Future<List<HeatmapDay>> getHeatmapData() async => [
    for (final (day, row) in await _dailyRows(182))
      HeatmapDay(
        dateKey: calendarDateKey(day),
        weekday: day.weekday,
        reviewsDone: row?.reviewsDone ?? 0,
      ),
  ];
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
  final int packId;
  final String packTitle;
  final double accuracy;
  final int reviewCount;

  const TopicAccuracy({
    required this.topicId,
    required this.topicName,
    required this.packId,
    required this.packTitle,
    required this.accuracy,
    required this.reviewCount,
  });
}

/// Weekly learning velocity.
class WeeklyVelocity {
  /// The first day of the week.
  final DateTime monday;
  final int count;

  const WeeklyVelocity({required this.monday, required this.count});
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
