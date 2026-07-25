import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';
import 'package:qe_edu/core/utils/clock.dart';

/// The engine that evaluates achievement triggers per §14.8.
class AchievementEngine {
  final QeDatabase db;
  final Clock clock;

  const AchievementEngine(this.db, this.clock);

  /// Called after a session finishes.
  Future<void> evaluateSessionFinish(
    int answersCount,
    int correctCount,
    bool isBefore0900,
  ) async {
    await db.transaction(() async {
      // first_steps
      await _unlockIfEligible('first_steps', 1);

      // perfect_20
      if (answersCount >= 20 && correctCount == answersCount) {
        await _unlockIfEligible('perfect_20', 1);
      }

      // early_bird
      if (isBefore0900) {
        await _unlockIfEligible('early_bird', 1);
      }
    });
  }

  /// Called after the streak updates (end of day or after session).
  Future<void> evaluateStreak(int currentStreak, int goalMetDays) async {
    await db.transaction(() async {
      // streak_7, streak_30, streak_100
      await _setProgress('streak_7', currentStreak);
      await _setProgress('streak_30', currentStreak);
      await _setProgress('streak_100', currentStreak);

      // goal_50
      await _setProgress('goal_50', goalMetDays);
    });
  }

  /// Called periodically or on stats view to check volume metrics.
  /// (reviews_100, reviews_1000, reviews_10000, xp_10000, mastered_50, mastered_500, comeback_25)
  Future<void> evaluateVolumeMetrics({
    required int lifetimeReviews,
    required int lifetimeXp,
    required int masteredCount,
    required int weakCures,
  }) async {
    await db.transaction(() async {
      await _setProgress('reviews_100', lifetimeReviews);
      await _setProgress('reviews_1000', lifetimeReviews);
      await _setProgress('reviews_10000', lifetimeReviews);
      await _setProgress('xp_10000', lifetimeXp);
      await _setProgress('mastered_50', masteredCount);
      await _setProgress('mastered_500', masteredCount);
      await _setProgress('comeback_25', weakCures);
    });
  }

  /// Called when a pack is imported.
  Future<void> evaluateImport(int activePacksCount) async {
    await db.transaction(() async {
      await _unlockIfEligible('first_import', 1);
      await _setProgress('packs_5', activePacksCount);
    });
  }

  /// Called when UI features are used (explorer).
  /// View names: 'search', 'browser', 'stats'
  Future<void> evaluateUiInteraction(String viewName) async {
    int bit = 0;
    if (viewName == 'search') bit = 1;
    if (viewName == 'browser') bit = 2;
    if (viewName == 'stats') bit = 4;

    if (bit == 0) return;

    await db.transaction(() async {
      final current = await _getProgress('explorer');
      final next = current | bit;
      if (next != current) {
        await _setProgress('explorer', next);
      }
    });
  }

  Future<int> _getProgress(String code) async {
    final row = await (db.select(
      db.achievements,
    )..where((t) => t.code.equals(code))).getSingleOrNull();
    return row?.progress ?? 0;
  }

  Future<void> _setProgress(String code, int progress) async {
    final def = AchievementCatalog.getByCode(code);
    if (def == null) return;

    final row = await (db.select(
      db.achievements,
    )..where((t) => t.code.equals(code))).getSingleOrNull();

    if (row != null && row.unlockedAt != null) return; // Already unlocked

    int newProgress = progress;
    // Cap progress at target
    if (newProgress > def.target) newProgress = def.target;
    // For explorer, progress is bits, but target is 3 interactions (7 = 1|2|4).
    if (code == 'explorer') {
      int count = 0;
      if ((progress & 1) != 0) count++;
      if ((progress & 2) != 0) count++;
      if ((progress & 4) != 0) count++;
      if (count < 3) {
        newProgress = progress; // Store bitmask until target (3) met
      } else {
        newProgress = 3;
      }
    }

    if (row == null) {
      await db
          .into(db.achievements)
          .insert(
            AchievementsCompanion.insert(code: code, progress: const Value(0)),
          );
    }

    if (newProgress >= def.target) {
      await db
          .update(db.achievements)
          .replace(
            Achievement(
              code: code,
              progress: def.target,
              unlockedAt: clock.now().millisecondsSinceEpoch,
              seen: false,
            ),
          );
    } else {
      if (row == null || row.progress != newProgress) {
        await (db.update(db.achievements)..where((t) => t.code.equals(code)))
            .write(AchievementsCompanion(progress: Value(newProgress)));
      }
    }
  }

  Future<void> _unlockIfEligible(String code, int value) async {
    await _setProgress(code, value);
  }

  /// Returns un-seen achievements and marks them seen.
  Future<List<AchievementDef>> popUnseenCelebrations() async {
    final unseen = await (db.select(
      db.achievements,
    )..where((t) => t.seen.equals(false) & t.unlockedAt.isNotNull())).get();
    if (unseen.isEmpty) return [];

    await db.transaction(() async {
      for (final row in unseen) {
        await (db.update(db.achievements)
              ..where((t) => t.code.equals(row.code)))
            .write(const AchievementsCompanion(seen: Value(true)));
      }
    });

    return unseen
        .map((r) => AchievementCatalog.getByCode(r.code))
        .whereType<AchievementDef>()
        .toList();
  }
}
