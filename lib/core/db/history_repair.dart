import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/date_utils.dart';

const _doneKey = 'history_repair_v1';

/// Puts right what versions before the audit C-04, C-05 and C-07 fixes wrote
/// into `daily_stats`. Runs once per database file, so a restored old backup
/// gets it too. It only touches rows that carry proof of the fault.
Future<void> repairHistoryOnce(QeDatabase db) => db.transaction(() async {
  Future<String?> meta(String key) async => (await (db.select(
    db.appMeta,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;
  Future<void> setMeta(String key, String value) => db
      .into(db.appMeta)
      .insertOnConflictUpdate(AppMetaEntry(key: key, value: value));

  if (await meta(_doneKey) != null) return;

  // streak_after is only ever written when a day's goal is met, so a day that
  // has it was completed, whatever the catch-up made of it later.
  await db.customStatement('''
    UPDATE daily_stats SET goal_met = 1, freeze_consumed = 0
    WHERE goal_met = 0 AND streak_after IS NOT NULL
  ''');

  // The goal bonus counted as one more answer than the log has for that day.
  await db.customStatement('''
    WITH logged AS MATERIALIZED (
      SELECT date(reviewed_at / 1000, 'unixepoch', 'localtime', '-4 hours')
        AS day, COUNT(*) AS answers
      FROM review_log GROUP BY day
    )
    UPDATE daily_stats SET reviews_done = reviews_done - 1
    WHERE goal_met = 1 AND (date_key, reviews_done) IN (
      SELECT day, answers + 1 FROM logged
    )
  ''');

  // A completed day read as missed had also reset the streak. Count it again
  // from the days; it is only raised, never lowered.
  final lastOpenKey = await meta('last_open_date_key');
  final lastOpen = lastOpenKey == null ? null : DateTime.tryParse(lastOpenKey);
  if (lastOpen != null) {
    final days = {
      for (final d in await db.select(db.dailyStats).get()) d.dateKey: d,
    };
    int streak = 0;
    for (int i = 0; ; i++) {
      final day =
          days[calendarDateKey(
            DateTime(lastOpen.year, lastOpen.month, lastOpen.day - i),
          )];
      if (day != null && day.goalMet) {
        streak++;
      } else if (i > 0 && !(day?.freezeConsumed ?? false)) {
        // The last open day itself may still be in progress.
        break;
      }
    }
    for (final key in const ['streak_current', 'streak_best']) {
      final stored = int.tryParse(await meta(key) ?? '') ?? 0;
      if (streak > stored) await setMeta(key, '$streak');
    }
  }

  await setMeta(_doneKey, '1');
});
