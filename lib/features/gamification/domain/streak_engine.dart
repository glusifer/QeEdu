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

  /// Catch-up evaluation for freezes on app startup
  Future<void> evaluateCatchup(DateTime now) async {
    final todayKey = dateKey(now);
    final lastOpenRow = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('last_open_date_key'))).getSingleOrNull();
    final lastOpenKey = lastOpenRow?.value;

    if (lastOpenKey == null) {
      // First open ever
      await db
          .into(db.appMeta)
          .insertOnConflictUpdate(
            AppMetaEntry(key: 'last_open_date_key', value: todayKey),
          );
      return;
    }

    if (lastOpenKey == todayKey) return;

    final lastOpenDate = DateTime.parse(lastOpenKey);
    final todayDate = DateTime(now.year, now.month, now.day);

    // Check missing days
    int missedDays =
        todayDate.difference(lastOpenDate).inDays -
        1; // -1 because we don't count today or lastOpenDate
    if (missedDays > 0) {
      // Did we complete the goal on lastOpenDate?
      // Actually, if we didn't complete the goal on lastOpenDate, it should have been caught on lastOpenDate end...
      // But we evaluate on startup, so lastOpenDate is already past.
      final lastOpenStat = await (db.select(
        db.dailyStats,
      )..where((t) => t.dateKey.equals(lastOpenKey))).getSingleOrNull();
      if (lastOpenStat != null && !lastOpenStat.goalMet) {
        missedDays++; // count last open date as missed too if goal wasn't met
      } else if (lastOpenStat == null) {
        // It means we opened it but didn't even do a review, so no daily_stats row. We missed it.
        missedDays++;
      }

      if (missedDays > 0) {
        final freezeCountRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('freeze_count'))).getSingleOrNull();
        int freezeCount = int.tryParse(freezeCountRow?.value ?? '0') ?? 0;

        for (int i = 0; i < missedDays; i++) {
          final missingDay = lastOpenDate.add(Duration(days: i + 1));
          final missingKey = dateKey(missingDay);

          if (freezeCount > 0) {
            freezeCount--;
            await db
                .into(db.dailyStats)
                .insertOnConflictUpdate(
                  DailyStatsCompanion.insert(
                    dateKey: missingKey,
                    goalMet: const Value(false),
                    freezeConsumed: const Value(true),
                  ),
                );
          } else {
            // Streak broken
            await db
                .into(db.appMeta)
                .insertOnConflictUpdate(
                  const AppMetaEntry(key: 'streak_current', value: '0'),
                );
            // Insert 0-activity daily_stats row to prevent heatmap holes
            await db
                .into(db.dailyStats)
                .insertOnConflictUpdate(
                  DailyStatsCompanion.insert(
                    dateKey: missingKey,
                    goalMet: const Value(false),
                    freezeConsumed: const Value(false),
                  ),
                );
          }
        }
        await db
            .into(db.appMeta)
            .insertOnConflictUpdate(
              AppMetaEntry(key: 'freeze_count', value: freezeCount.toString()),
            );
      }
    } else if (missedDays == 0) {
      // Just check if lastOpenDate was completed
      final lastOpenStat = await (db.select(
        db.dailyStats,
      )..where((t) => t.dateKey.equals(lastOpenKey))).getSingleOrNull();
      if (lastOpenStat == null || !lastOpenStat.goalMet) {
        // Did not meet goal yesterday. Use a freeze or lose streak.
        final freezeCountRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('freeze_count'))).getSingleOrNull();
        int freezeCount = int.tryParse(freezeCountRow?.value ?? '0') ?? 0;

        if (freezeCount > 0) {
          freezeCount--;
          await db
              .into(db.appMeta)
              .insertOnConflictUpdate(
                AppMetaEntry(
                  key: 'freeze_count',
                  value: freezeCount.toString(),
                ),
              );
          await db
              .into(db.dailyStats)
              .insertOnConflictUpdate(
                DailyStatsCompanion.insert(
                  dateKey: lastOpenKey,
                  goalMet: const Value(false),
                  freezeConsumed: const Value(true),
                ),
              );
        } else {
          await db
              .into(db.appMeta)
              .insertOnConflictUpdate(
                const AppMetaEntry(key: 'streak_current', value: '0'),
              );
        }
      }
    }

    await db
        .into(db.appMeta)
        .insertOnConflictUpdate(
          AppMetaEntry(key: 'last_open_date_key', value: todayKey),
        );
  }
}
