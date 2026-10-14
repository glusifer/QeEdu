import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

/// Localized display text for [AchievementDef]s (F-27).
///
/// The domain catalog keeps its English fields for the engine and tests;
/// the UI resolves names, descriptions and group headers through these
/// lookups, falling back to the English field for unknown codes.
extension AchievementText on AppLocalizations {
  String achievementName(AchievementDef d) {
    switch (d.code) {
      case 'first_steps':
        return achievementFirstStepsName;
      case 'streak_7':
        return achievementStreak7Name;
      case 'streak_30':
        return achievementStreak30Name;
      case 'streak_100':
        return achievementStreak100Name;
      case 'goal_50':
        return achievementGoal50Name;
      case 'early_bird':
        return achievementEarlyBirdName;
      case 'reviews_100':
        return achievementReviews100Name;
      case 'reviews_1000':
        return achievementReviews1000Name;
      case 'reviews_10000':
        return achievementReviews10000Name;
      case 'perfect_20':
        return achievementPerfect20Name;
      case 'xp_10000':
        return achievementXp10000Name;
      case 'mastered_50':
        return achievementMastered50Name;
      case 'mastered_500':
        return achievementMastered500Name;
      case 'comeback_25':
        return achievementComeback25Name;
      case 'topic_master':
        return achievementTopicMasterName;
      case 'pack_complete':
        return achievementPackCompleteName;
      case 'first_import':
        return achievementFirstImportName;
      case 'packs_5':
        return achievementPacks5Name;
      case 'explorer':
        return achievementExplorerName;
      default:
        return d.name;
    }
  }

  String achievementDescription(AchievementDef d) {
    switch (d.code) {
      case 'first_steps':
        return achievementFirstStepsDescription;
      case 'streak_7':
        return achievementStreak7Description;
      case 'streak_30':
        return achievementStreak30Description;
      case 'streak_100':
        return achievementStreak100Description;
      case 'goal_50':
        return achievementGoal50Description;
      case 'early_bird':
        return achievementEarlyBirdDescription;
      case 'reviews_100':
        return achievementReviews100Description;
      case 'reviews_1000':
        return achievementReviews1000Description;
      case 'reviews_10000':
        return achievementReviews10000Description;
      case 'perfect_20':
        return achievementPerfect20Description;
      case 'xp_10000':
        return achievementXp10000Description;
      case 'mastered_50':
        return achievementMastered50Description;
      case 'mastered_500':
        return achievementMastered500Description;
      case 'comeback_25':
        return achievementComeback25Description;
      case 'topic_master':
        return achievementTopicMasterDescription;
      case 'pack_complete':
        return achievementPackCompleteDescription;
      case 'first_import':
        return achievementFirstImportDescription;
      case 'packs_5':
        return achievementPacks5Description;
      case 'explorer':
        return achievementExplorerDescription;
      default:
        return d.description;
    }
  }

  String achievementGroup(String group) {
    switch (group) {
      case 'Consistency':
        return achievementGroupConsistency;
      case 'Volume':
        return achievementGroupVolume;
      case 'Mastery':
        return achievementGroupMastery;
      case 'Collection':
        return achievementGroupCollection;
      default:
        return group;
    }
  }
}
