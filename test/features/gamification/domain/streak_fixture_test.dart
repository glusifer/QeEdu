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
