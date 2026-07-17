import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

/// Provides the AchievementEngine.
final achievementEngineProvider = Provider<AchievementEngine>((ref) {
  final db = ref.watch(dbProvider);
  return AchievementEngine(db);
});

/// Re-export streak engine provider so gamification features are central.
final streakEngineProvider = Provider<StreakEngine>((ref) {
  final db = ref.watch(dbProvider);
  final ach = ref.watch(achievementEngineProvider);
  return StreakEngine(db: db, config: const SrsConfig(), achievementEngine: ach);
});
