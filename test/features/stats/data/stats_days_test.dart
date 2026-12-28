import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

import '../../../support/study_db.dart';

class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;
  @override
  DateTime now() => _now;
}

/// Statistics count in the same 04:00 days as the study engine (audit C-26,
/// G-06, G-07, G-08).
void main() {
  late QeDatabase db;
  // Still the study day of Tuesday 10 March.
  final lateNight = DateTime(2026, 3, 11, 1);

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  ReviewStatesCompanion due(int inDays) => ReviewStatesCompanion(
    srsState: const Value('review'),
    dueAt: Value(dueFrom(lateNight, inDays)),
  );

  Future<void> addDay(String key, {int reviews = 0, int correct = 0}) => db
      .into(db.dailyStats)
      .insert(
        DailyStatsCompanion.insert(
          dateKey: key,
          reviewsDone: Value(reviews),
          correctDone: Value(correct),
          timeMs: Value(reviews * 1000),
        ),
      );

  test(
    'after midnight, the forecast and the chapter agree with Home (G-06)',
    () async {
      await seedPack(db, chapters: {'T': 5});
      await setReviewState(db, 1, due(-2));
      await setReviewState(db, 2, due(0));
      await setReviewState(
        db,
        3,
        due(0).copyWith(srsState: const Value('relearning')),
      );
      await setReviewState(db, 4, due(1));

      final clock = _FixedClock(lateNight);
      final home = await db.learningDao.getDueCount(
        logicalDayEnd(lateNight).millisecondsSinceEpoch,
      );
      final forecast = await StatsRepository(db, clock).getDueForecast(3);
      final chapter = await LibraryRepository(
        db,
        clock,
      ).getChapterDetailStats(1);

      expect(home, 3);
      expect(forecast.map((d) => (d.dateKey, d.dueCount)), [
        ('2026-03-10', 3),
        ('2026-03-11', 1),
        ('2026-03-12', 0),
      ]);
      expect(chapter!.due, 3);
    },
  );

  test('a 7-day window holds 7 days (G-07)', () async {
    await addDay('2026-03-03', reviews: 100);
    await addDay('2026-03-04', reviews: 10, correct: 5);
    await addDay('2026-03-10', reviews: 10, correct: 5);
    final stats = StatsRepository(db, _FixedClock(lateNight));

    expect(await stats.getAccuracy(7), 0.5);
    expect(await stats.getTimeStudiedMs(7), 20000);
    expect((await stats.getActivityData(7)).map((d) => d.reviewsDone), [
      10,
      0,
      0,
      0,
      0,
      0,
      10,
    ]);
  });

  test(
    'weeks are ISO weeks, and quiet ones stay in the chart (G-08)',
    () async {
      expect(isoWeekKey(DateTime(2025, 12, 28)), '2025-W52');
      expect(isoWeekKey(DateTime(2025, 12, 30)), '2026-W01');
      expect(isoWeekKey(DateTime(2027, 1, 3)), '2026-W53');

      final now = DateTime(2026, 1, 14, 12);
      final stats = StatsRepository(db, _FixedClock(now));
      expect(await stats.getLearningVelocity(4), isEmpty);

      await seedPack(db);
      await logAnswer(db, 1, DateTime(2025, 12, 30, 12), interval: (20, 45));
      expect(
        (await stats.getLearningVelocity(
          4,
        )).map((w) => (isoWeekKey(w.monday), w.count)),
        [('2025-W52', 0), ('2026-W01', 1), ('2026-W02', 0), ('2026-W03', 0)],
      );
    },
  );

  test('new cards from before midnight count for the goal (C-26)', () async {
    await seedPack(db, chapters: {'T': 20});
    await addDay('2026-03-10', reviews: 10);
    // The limit was used up at 23:00; nothing is due.
    for (var id = 1; id <= 10; id++) {
      await logAnswer(db, id, DateTime(2026, 3, 10, 23), wasNew: true);
    }

    final met = await StreakEngine(
      db: db,
      config: const SrsConfig(dailyNewLimit: 10),
    ).evaluateGoalAfterReview('2026-03-10', lateNight.millisecondsSinceEpoch);
    expect(met, isTrue);
  });
}
