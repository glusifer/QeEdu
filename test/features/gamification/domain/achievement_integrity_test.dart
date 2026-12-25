import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';

void main() {
  group('AchievementCatalog Integrity & Wiring Guard (FR-H6)', () {
    // Map code -> trigger site description
    final Map<String, String> triggerMap = {
      'first_steps': 'evaluateSessionFinish (session_state_provider.dart)',
      'streak_7': 'evaluateStreak (streak_engine.dart)',
      'streak_30': 'evaluateStreak (streak_engine.dart)',
      'streak_100': 'evaluateStreak (streak_engine.dart)',
      'goal_50': 'evaluateStreak (streak_engine.dart)',
      'early_bird': 'evaluateSessionFinish (session_state_provider.dart)',
      'reviews_100': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'reviews_1000': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'reviews_10000': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'perfect_20': 'evaluateSessionFinish (session_state_provider.dart)',
      'xp_10000': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'mastered_50': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'mastered_500': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'comeback_25': 'evaluateVolumeMetrics (session_state_provider.dart)',
      'topic_master': 'evaluateMastery (session_state_provider.dart)',
      'pack_complete': 'evaluateMastery (session_state_provider.dart)',
      'first_import': 'evaluateImport (import_repository.dart)',
      'packs_5': 'evaluateImport (import_repository.dart)',
      'explorer':
          'evaluateUiInteraction (search_screen / question_browser / stats_screen)',
    };

    test('all catalog codes must be registered in trigger map', () {
      final catalogCodes = AchievementCatalog.all.map((a) => a.code).toSet();
      for (final code in catalogCodes) {
        expect(
          triggerMap.containsKey(code),
          isTrue,
          reason:
              'Achievement $code is defined in AchievementCatalog but missing from trigger map!',
        );
      }
    });

    test('catalog contains exactly 19 achievements', () {
      expect(AchievementCatalog.all.length, 19);
    });
  });
}
