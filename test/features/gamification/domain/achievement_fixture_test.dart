import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';

import '../../../support/study_db.dart';

void main() {
  late QeDatabase db;
  late AchievementEngine engine;

  setUp(() {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    engine = AchievementEngine(db, const SystemClock());
  });

  tearDown(() async {
    await db.close();
  });

  group('AchievementEngine Triggers (FR-H6)', () {
    test(
      'evaluateVolumeMetrics updates progress for volume achievements',
      () async {
        await engine.evaluateVolumeMetrics(
          lifetimeReviews: 150,
          lifetimeXp: 12000,
          masteredCount: 60,
          weakCures: 10,
        );

        final rev100 = await (db.select(
          db.achievements,
        )..where((t) => t.code.equals('reviews_100'))).getSingle();
        expect(rev100.unlockedAt, isNotNull);

        final xp10k = await (db.select(
          db.achievements,
        )..where((t) => t.code.equals('xp_10000'))).getSingle();
        expect(xp10k.unlockedAt, isNotNull);

        final mastered50 = await (db.select(
          db.achievements,
        )..where((t) => t.code.equals('mastered_50'))).getSingle();
        expect(mastered50.unlockedAt, isNotNull);
      },
    );

    test(
      'evaluateUiInteraction bitmask unlocks explorer when all 3 views visited',
      () async {
        await engine.evaluateUiInteraction('search'); // bit 1 (1)
        await engine.evaluateUiInteraction('browser'); // bit 2 (3)
        await engine.evaluateUiInteraction('stats'); // bit 4 (7)

        final explorer = await (db.select(
          db.achievements,
        )..where((t) => t.code.equals('explorer'))).getSingle();
        expect(explorer.progress, 3);
        expect(explorer.unlockedAt, isNotNull);
      },
    );

    test('one view is not all three (G-04)', () async {
      for (final view in ['stats', 'stats', 'search']) {
        await engine.evaluateUiInteraction(view);
      }
      final explorer = await (db.select(
        db.achievements,
      )..where((t) => t.code.equals('explorer'))).getSingle();
      expect(explorer.progress, 2);
      expect(explorer.unlockedAt, isNull);
    });

    test('views visited before the update still count', () async {
      // The old format: 2 = the browser.
      await db
          .into(db.achievements)
          .insert(
            AchievementsCompanion.insert(
              code: 'explorer',
              progress: const Value(2),
            ),
          );
      await engine.evaluateUiInteraction('search');
      await engine.evaluateUiInteraction('stats');
      final explorer = await db.select(db.achievements).getSingle();
      expect(explorer.unlockedAt, isNotNull);
    });

    test('a mastered chapter and a mastered pack count (C-23)', () async {
      Future<Set<String>> unlocked() async => {
        for (final a in await db.select(db.achievements).get())
          if (a.unlockedAt != null) a.code,
      };
      const mastered = ReviewStatesCompanion(
        srsState: Value('review'),
        intervalDays: Value(60),
        consecutiveCorrect: Value(5),
      );
      await seedPack(db, chapters: {'A': 2, 'B': 1});
      await setReviewState(db, 1, mastered);
      await engine.evaluateMastery();
      expect(await unlocked(), isEmpty);

      await setReviewState(db, 2, mastered);
      await engine.evaluateMastery();
      expect(await unlocked(), {'topic_master'});

      await setReviewState(db, 3, mastered);
      await engine.evaluateMastery();
      expect(await unlocked(), {'topic_master', 'pack_complete'});
    });
  });
}
