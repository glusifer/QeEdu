import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';
import 'package:qe_edu/features/learning/domain/mastery.dart';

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
      await _setProgress('first_steps', 1);

      // perfect_20
      if (answersCount >= 20 && correctCount == answersCount) {
        await _setProgress('perfect_20', 1);
      }

      // early_bird
      if (isBefore0900) {
        await _setProgress('early_bird', 1);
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
      await _setProgress('first_import', 1);
      await _setProgress('packs_5', activePacksCount);
    });
  }

  /// Called after a session: a whole chapter or a whole pack mastered.
  Future<void> evaluateMastery() async {
    for (final (code, column) in [
      ('topic_master', db.questions.topicId),
      ('pack_complete', db.questions.packId),
    ]) {
      if ((await _find(code))?.unlockedAt != null) continue;
      final open = db.questions.id.count(
        filter: masteredWhere(db.reviewStates).not(),
      );
      final complete =
          db.selectOnly(db.questions).join([
              innerJoin(
                db.reviewStates,
                db.reviewStates.questionId.equalsExp(db.questions.id),
                useColumns: false,
              ),
            ])
            ..addColumns([column])
            ..where(db.questions.isActive.equals(true))
            ..groupBy([column], having: open.equals(0))
            ..limit(1);
      if ((await complete.get()).isNotEmpty) await _setProgress(code, 1);
    }
  }

  static const _explorerViews = {'search': 1, 'browser': 2, 'stats': 4};
  static const _explorerKey = 'explorer_views';

  /// Called when UI features are used (explorer).
  /// View names: 'search', 'browser', 'stats'
  Future<void> evaluateUiInteraction(String viewName) async {
    final bit = _explorerViews[viewName];
    if (bit == null) return;

    await db.transaction(() async {
      final meta = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals(_explorerKey))).getSingleOrNull();
      // Earlier versions kept the visited views in the progress number, so
      // Stats alone (4) counted as all three (audit G-04).
      final before =
          int.tryParse(meta?.value ?? '') ??
          (await _find('explorer'))?.progress ??
          0;
      final views = before | bit;
      if (meta != null && views == before) return;
      await db
          .into(db.appMeta)
          .insertOnConflictUpdate(
            AppMetaEntry(key: _explorerKey, value: '$views'),
          );
      await _setProgress(
        'explorer',
        _explorerViews.values.where((v) => views & v != 0).length,
      );
    });
  }

  Future<Achievement?> _find(String code) => (db.select(
    db.achievements,
  )..where((t) => t.code.equals(code))).getSingleOrNull();

  Future<void> _setProgress(String code, int value) async {
    final def = AchievementCatalog.getByCode(code);
    if (def == null) return;
    final row = await _find(code);
    if (row?.unlockedAt != null) return;

    final progress = value.clamp(0, def.target);
    if (row != null && row.progress == progress) return;
    final unlocked = progress == def.target;
    await db
        .into(db.achievements)
        .insertOnConflictUpdate(
          Achievement(
            code: code,
            progress: progress,
            unlockedAt: unlocked ? clock.now().millisecondsSinceEpoch : null,
            seen: false,
          ),
        );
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
