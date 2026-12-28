import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class StreakEngine {
  final QeDatabase db;
  final SrsConfig config;
  final AchievementEngine? achievementEngine;

  const StreakEngine({
    required this.db,
    required this.config,
    this.achievementEngine,
  });

  /// Evaluates and updates the daily goal after a review.
  /// Returns [true] if the daily goal was newly met on this review.
  Future<bool> evaluateGoalAfterReview(String dateKey, int nowMs) async {
    // 1. Get current stats for today
    final stat = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.equals(dateKey))).getSingleOrNull();
    if (stat == null) return false;

    // If already met today, nothing to do for streak increment
    if (stat.goalMet) return false;

    final reviewsDone = stat.reviewsDone;

    bool isMet = false;

    // Condition A: reviews >= dailyGoalReviews
    if (reviewsDone >= config.dailyGoalReviews) {
      isMet = true;
    } else if (reviewsDone >= 1) {
      // Condition B: small backlog clause
      final dueLearning = await db.learningDao.getDueLearningCards(nowMs, 1);
      final dueReview = await db.learningDao.getDueReviewCards(nowMs, 1);

      if (dueLearning.isEmpty && dueReview.isEmpty) {
        // Also check new intake exhausted
        final startOfTodayMs = DateTime.fromMillisecondsSinceEpoch(nowMs)
            .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)
            .millisecondsSinceEpoch;
        final newSeenToday = await db.learningDao.getNewSeenToday(
          startOfTodayMs,
        );
        final remainingNew = config.dailyNewLimit - newSeenToday;

        if (remainingNew <= 0) {
          isMet = true;
        } else {
          // Check if there are any fresh cards available to fulfill remainingNew
          final freshAvailable = await db.learningDao.getNewCards(1);
          if (freshAvailable.isEmpty) {
            isMet = true;
          }
        }
      }
    }

    if (isMet) {
      // Mark goal met
      await (db.update(db.dailyStats)..where((t) => t.dateKey.equals(dateKey)))
          .write(const DailyStatsCompanion(goalMet: Value(true)));

      // Increment streak
      final currentStreakRow = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
      int currentStreak = int.tryParse(currentStreakRow?.value ?? '0') ?? 0;
      currentStreak++;

      await db
          .into(db.appMeta)
          .insertOnConflictUpdate(
            AppMetaEntry(
              key: 'streak_current',
              value: currentStreak.toString(),
            ),
          );

      // Update best streak
      final bestStreakRow = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('streak_best'))).getSingleOrNull();
      final int bestStreak = int.tryParse(bestStreakRow?.value ?? '0') ?? 0;
      if (currentStreak > bestStreak) {
        await db
            .into(db.appMeta)
            .insertOnConflictUpdate(
              AppMetaEntry(key: 'streak_best', value: currentStreak.toString()),
            );
      }

      // Update streak for today (XP logic moved to XpEngine)
      await (db.update(db.dailyStats)..where((t) => t.dateKey.equals(dateKey)))
          .write(DailyStatsCompanion(streakAfter: Value(currentStreak)));

      // Check freeze earn (1 per 7 days)
      if (currentStreak > 0 && currentStreak % 7 == 0) {
        final freezeCountRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('freeze_count'))).getSingleOrNull();
        int freezeCount = int.tryParse(freezeCountRow?.value ?? '0') ?? 0;
        if (freezeCount < 2) {
          freezeCount++;
          await db
              .into(db.appMeta)
              .insertOnConflictUpdate(
                AppMetaEntry(
                  key: 'freeze_count',
                  value: freezeCount.toString(),
                ),
              );
        }
      }

      // Achievement evaluation
      if (achievementEngine != null) {
        final exp = db.dailyStats.dateKey.count();
        final query = db.selectOnly(db.dailyStats)
          ..addColumns([exp])
          ..where(db.dailyStats.goalMet.equals(true));
        final result = await query.getSingle();
        final goalMetDays = result.read(exp) ?? 0;

        await achievementEngine!.evaluateStreak(currentStreak, goalMetDays);
      }
      return true;
    }
    return false;
  }

  /// Settles every day that ended since the last open (§13.12.4): the last
  /// open day itself when its goal wasn't met, and each day after it up to, but
  /// not including, today. Each missed day consumes a freeze in date order; with
  /// none left the streak breaks.
  ///
  /// Days are logical days (they start at 04:00) and are stepped as calendar
  /// dates, so opening the app after midnight doesn't end the day early and a
  /// clock change can't skip or repeat one (audit C-04, C-05).
  Future<void> evaluateCatchup(DateTime now) => db.transaction(() async {
    final todayKey = dateKey(now);
    final lastOpenKey = await _meta('last_open_date_key');
    if (lastOpenKey == todayKey) return;

    if (lastOpenKey != null) {
      final lastOpen = DateTime.parse(lastOpenKey);
      final initialFreezes = int.tryParse(await _meta('freeze_count') ?? '');
      int freezes = initialFreezes ?? 0;
      bool broken = false;
      int metSinceBreak = 0;

      for (int i = 0; ; i++) {
        final day = DateTime(lastOpen.year, lastOpen.month, lastOpen.day + i);
        final key = calendarDateKey(day);
        // yyyy-MM-dd keys sort in date order.
        if (key.compareTo(todayKey) > 0) break;

        final stat = await (db.select(
          db.dailyStats,
        )..where((t) => t.dateKey.equals(key))).getSingleOrNull();
        if (stat != null && stat.goalMet) {
          metSinceBreak++;
          continue;
        }
        // Today isn't over, and a day that already used a freeze is settled.
        if (key == todayKey || (stat?.freezeConsumed ?? false)) continue;

        final frozen = freezes > 0;
        if (frozen) {
          freezes--;
        } else {
          broken = true;
          metSinceBreak = 0;
        }
        // Also leaves a row for days without activity, so the heatmap has no
        // holes. Only these columns are written: the day's counts stay.
        await db
            .into(db.dailyStats)
            .insertOnConflictUpdate(
              DailyStatsCompanion.insert(
                dateKey: key,
                goalMet: const Value(false),
                freezeConsumed: Value(frozen),
              ),
            );
      }

      if (freezes != (initialFreezes ?? 0)) {
        await _setMeta('freeze_count', '$freezes');
      }
      if (broken) await _setMeta('streak_current', '$metSinceBreak');
    }

    await _setMeta('last_open_date_key', todayKey);
  });

  Future<String?> _meta(String key) async => (await (db.select(
    db.appMeta,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _setMeta(String key, String value) => db
      .into(db.appMeta)
      .insertOnConflictUpdate(AppMetaEntry(key: key, value: value));
}
