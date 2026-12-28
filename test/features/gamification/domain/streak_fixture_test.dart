import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

void main() {
  late QeDatabase db;
  late StreakEngine engine;
  late SrsConfig config;

  setUp(() {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    config = const SrsConfig(dailyGoalReviews: 20, dailyNewLimit: 10);
    engine = StreakEngine(db: db, config: config);
  });

  tearDown(() async {
    await db.close();
  });

  group('evaluateCatchup', () {
    test(
      'first open ever sets last_open_date_key and does not break streak',
      () async {
        final now = DateTime(2023, 1, 1, 12, 0);
        await engine.evaluateCatchup(now);

        final lastOpenRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('last_open_date_key'))).getSingleOrNull();
        expect(lastOpenRow?.value, '2023-01-01');
      },
    );

    test(
      'opening next day without meeting goal consumes freeze if available',
      () async {
        await db
            .into(db.appMeta)
            .insert(
              const AppMetaEntry(
                key: 'last_open_date_key',
                value: '2023-01-01',
              ),
            );
        await db
            .into(db.appMeta)
            .insert(const AppMetaEntry(key: 'streak_current', value: '5'));
        await db
            .into(db.appMeta)
            .insert(const AppMetaEntry(key: 'freeze_count', value: '1'));

        final nextDay = DateTime(2023, 1, 2, 12, 0);
        await engine.evaluateCatchup(nextDay);

        final freezeCount = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('freeze_count'))).getSingle();
        expect(freezeCount.value, '0');

        final currentStreak = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('streak_current'))).getSingle();
        expect(currentStreak.value, '5'); // streak preserved
      },
    );

    test(
      'opening next day without meeting goal and no freeze breaks streak',
      () async {
        await db
            .into(db.appMeta)
            .insert(
              const AppMetaEntry(
                key: 'last_open_date_key',
                value: '2023-01-01',
              ),
            );
        await db
            .into(db.appMeta)
            .insert(const AppMetaEntry(key: 'streak_current', value: '5'));
        await db
            .into(db.appMeta)
            .insert(const AppMetaEntry(key: 'freeze_count', value: '0'));

        final nextDay = DateTime(2023, 1, 2, 12, 0);
        await engine.evaluateCatchup(nextDay);

        final currentStreak = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('streak_current'))).getSingle();
        expect(currentStreak.value, '0'); // streak broken
      },
    );
  });

  group('evaluateCatchup writes the days that were missed (C-04, C-05)', () {
    Future<void> seed({
      required String lastOpen,
      required int streak,
      int freezes = 0,
      Map<String, int> metDays = const {},
      Map<String, int> unmetDays = const {},
    }) async {
      for (final e in {
        'last_open_date_key': lastOpen,
        'streak_current': '$streak',
        'freeze_count': '$freezes',
      }.entries) {
        await db
            .into(db.appMeta)
            .insert(AppMetaEntry(key: e.key, value: e.value));
      }
      for (final (days, met) in [(metDays, true), (unmetDays, false)]) {
        for (final e in days.entries) {
          await db
              .into(db.dailyStats)
              .insert(
                DailyStatsCompanion.insert(
                  dateKey: e.key,
                  reviewsDone: Value(e.value),
                  goalMet: Value(met),
                ),
              );
        }
      }
    }

    Future<String?> meta(String key) async => (await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

    // date_key -> 'reviews met|frozen|missed'
    Future<Map<String, String>> days() async => {
      for (final d in await db.select(db.dailyStats).get())
        d.dateKey:
            '${d.reviewsDone} '
            '${d.goalMet
                ? 'met'
                : d.freezeConsumed
                ? 'frozen'
                : 'missed'}',
    };

    test('the last completed day stays completed', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 5,
        metDays: {'2026-11-10': 20},
      );

      await engine.evaluateCatchup(DateTime(2026, 11, 13, 9));

      expect(await days(), {
        '2026-11-10': '20 met',
        '2026-11-11': '0 missed',
        '2026-11-12': '0 missed',
      });
      expect(await meta('streak_current'), '0');
      expect(await meta('last_open_date_key'), '2026-11-13');
    });

    test('an unfinished last day is missed too and keeps its counts', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 5,
        unmetDays: {'2026-11-10': 7},
      );

      await engine.evaluateCatchup(DateTime(2026, 11, 12, 9));

      expect(await days(), {
        '2026-11-10': '7 missed',
        '2026-11-11': '0 missed',
      });
    });

    test('freezes cover missed days in date order', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 14,
        freezes: 2,
        metDays: {'2026-11-10': 20},
      );

      await engine.evaluateCatchup(DateTime(2026, 11, 13, 9));

      expect(await days(), {
        '2026-11-10': '20 met',
        '2026-11-11': '0 frozen',
        '2026-11-12': '0 frozen',
      });
      expect(await meta('streak_current'), '14');
      expect(await meta('freeze_count'), '0');
    });

    test('opening after midnight but before 04:00 keeps the streak', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 5,
        metDays: {'2026-11-10': 20},
      );

      // 02:00 on the 12th still belongs to the 11th, which is not over yet.
      await engine.evaluateCatchup(DateTime(2026, 11, 12, 2));

      expect(await days(), {'2026-11-10': '20 met'});
      expect(await meta('streak_current'), '5');
      expect(await meta('last_open_date_key'), '2026-11-11');
    });

    test('running again on the same day changes nothing', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 14,
        freezes: 2,
        metDays: {'2026-11-10': 20},
      );

      await engine.evaluateCatchup(DateTime(2026, 11, 12, 9));
      await engine.evaluateCatchup(DateTime(2026, 11, 12, 18));

      expect(await days(), {'2026-11-10': '20 met', '2026-11-11': '0 frozen'});
      expect(await meta('freeze_count'), '1');
    });

    test('two resumes at the same moment consume one freeze', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 14,
        freezes: 2,
        metDays: {'2026-11-10': 20},
      );

      final now = DateTime(2026, 11, 12, 9);
      await Future.wait([
        engine.evaluateCatchup(now),
        engine.evaluateCatchup(now),
      ]);

      expect(await meta('freeze_count'), '1');
    });

    test('days completed after the break start a new streak', () async {
      // The app stayed open overnight, so the 11th was completed before the
      // catch-up could settle the 10th.
      await seed(
        lastOpen: '2026-11-10',
        streak: 6,
        unmetDays: {'2026-11-10': 3},
        metDays: {'2026-11-11': 20},
      );

      await engine.evaluateCatchup(DateTime(2026, 11, 12, 9));

      expect(await meta('streak_current'), '1');
    });

    test('a clock set back does not break the streak', () async {
      await seed(
        lastOpen: '2026-11-10',
        streak: 5,
        metDays: {'2026-11-10': 20},
      );

      await engine.evaluateCatchup(DateTime(2026, 11, 8, 9));

      expect(await days(), {'2026-11-10': '20 met'});
      expect(await meta('streak_current'), '5');
    });
  });

  group('evaluateGoalAfterReview', () {
    test('returns false if goal already met', () async {
      await db
          .into(db.dailyStats)
          .insert(
            const DailyStatsCompanion(
              dateKey: Value('2023-01-01'),
              goalMet: Value(true),
              reviewsDone: Value(20),
            ),
          );

      final newlyMet = await engine.evaluateGoalAfterReview(
        '2023-01-01',
        DateTime(2023, 1, 1).millisecondsSinceEpoch,
      );
      expect(newlyMet, isFalse);
    });

    test(
      'returns true and increments streak when daily goal is reached',
      () async {
        await db
            .into(db.appMeta)
            .insert(const AppMetaEntry(key: 'streak_current', value: '2'));
        await db
            .into(db.appMeta)
            .insert(const AppMetaEntry(key: 'xp_total', value: '100'));
        await db
            .into(db.dailyStats)
            .insert(
              const DailyStatsCompanion(
                dateKey: Value('2023-01-01'),
                goalMet: Value(false),
                reviewsDone: Value(20), // meets goal
                xpEarned: Value(50),
              ),
            );

        final newlyMet = await engine.evaluateGoalAfterReview(
          '2023-01-01',
          DateTime(2023, 1, 1).millisecondsSinceEpoch,
        );
        expect(newlyMet, isTrue);

        final currentStreak = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('streak_current'))).getSingle();
        expect(currentStreak.value, '3');
      },
    );
  });
}
