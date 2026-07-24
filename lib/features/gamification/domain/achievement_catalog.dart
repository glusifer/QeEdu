/// The static catalog of all achievements per §14.8.
class AchievementDef {
  final String code;
  final String name;
  final String description;
  final String group;
  final int target;
  final bool isSurprise; // early_bird and perfect_20

  const AchievementDef({
    required this.code,
    required this.name,
    required this.description,
    required this.group,
    required this.target,
    this.isSurprise = false,
  });
}

class AchievementCatalog {
  const AchievementCatalog._();

  static const List<AchievementDef> all = [
    // Consistency
    AchievementDef(
      code: 'first_steps',
      name: 'First Steps',
      description: 'Finish your first session',
      group: 'Consistency',
      target: 1,
    ),
    AchievementDef(
      code: 'streak_7',
      name: 'Week One',
      description: 'Reach a 7-day streak',
      group: 'Consistency',
      target: 7,
    ),
    AchievementDef(
      code: 'streak_30',
      name: 'Monthly',
      description: 'Reach a 30-day streak',
      group: 'Consistency',
      target: 30,
    ),
    AchievementDef(
      code: 'streak_100',
      name: 'Centurion',
      description: 'Reach a 100-day streak',
      group: 'Consistency',
      target: 100,
    ),
    AchievementDef(
      code: 'goal_50',
      name: 'Regular',
      description: 'Meet your daily goal 50 times',
      group: 'Consistency',
      target: 50,
    ),
    AchievementDef(
      code: 'early_bird',
      name: 'Early Bird',
      description: 'Finish a session before 09:00',
      group: 'Consistency',
      target: 1,
      isSurprise: true,
    ),

    // Volume
    AchievementDef(
      code: 'reviews_100',
      name: 'Century',
      description: 'Complete 100 reviews',
      group: 'Volume',
      target: 100,
    ),
    AchievementDef(
      code: 'reviews_1000',
      name: 'Grinder',
      description: 'Complete 1,000 reviews',
      group: 'Volume',
      target: 1000,
    ),
    AchievementDef(
      code: 'reviews_10000',
      name: 'Machine',
      description: 'Complete 10,000 reviews',
      group: 'Volume',
      target: 10000,
    ),
    AchievementDef(
      code: 'perfect_20',
      name: 'Flawless',
      description: '100% correct in a 20+ question session',
      group: 'Volume',
      target: 1,
      isSurprise: true,
    ),
    AchievementDef(
      code: 'xp_10000',
      name: 'XP Collector',
      description: 'Earn 10,000 XP',
      group: 'Volume',
      target: 10000,
    ),

    // Mastery
    AchievementDef(
      code: 'mastered_50',
      name: 'Solid Ground',
      description: 'Master 50 questions',
      group: 'Mastery',
      target: 50,
    ),
    AchievementDef(
      code: 'mastered_500',
      name: 'Rock',
      description: 'Master 500 questions',
      group: 'Mastery',
      target: 500,
    ),
    AchievementDef(
      code: 'comeback_25',
      name: 'Comeback',
      description: 'Cure 25 weak questions',
      group: 'Mastery',
      target: 25,
    ),
    AchievementDef(
      code: 'topic_master',
      name: 'Topic Master',
      description: 'Fully master one topic',
      group: 'Mastery',
      target: 1,
    ),
    AchievementDef(
      code: 'pack_complete',
      name: 'Pack Complete',
      description: 'Fully master one pack',
      group: 'Mastery',
      target: 1,
    ),

    // Collection
    AchievementDef(
      code: 'first_import',
      name: 'Librarian',
      description: 'Import your first pack',
      group: 'Collection',
      target: 1,
    ),
    AchievementDef(
      code: 'packs_5',
      name: 'Collector',
      description: 'Have 5 active packs',
      group: 'Collection',
      target: 5,
    ),
    AchievementDef(
      code: 'explorer',
      name: 'Explorer',
      description: 'Use Search, Browser, and Stats',
      group: 'Collection',
      target: 3,
    ), // tracks bits: 1=search, 2=browser, 4=stats
  ];

  static AchievementDef? getByCode(String code) {
    try {
      return all.firstWhere((a) => a.code == code);
    } catch (_) {
      return null;
    }
  }
}
