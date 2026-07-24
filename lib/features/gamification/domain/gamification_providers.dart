import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/core/utils/clock.dart';

/// Provides the AchievementEngine.
final achievementEngineProvider = Provider<AchievementEngine>((ref) {
  final db = ref.watch(dbProvider);
  return AchievementEngine(db, ref.watch(clockProvider));
});

/// Re-export streak engine provider so gamification features are central.
final streakEngineProvider = Provider<StreakEngine>((ref) {
  final db = ref.watch(dbProvider);
  final ach = ref.watch(achievementEngineProvider);
  final config = ref.watch(srsConfigProvider);
  return StreakEngine(db: db, config: config, achievementEngine: ach);
});
