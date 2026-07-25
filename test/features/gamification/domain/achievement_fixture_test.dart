import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';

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
  });
}
