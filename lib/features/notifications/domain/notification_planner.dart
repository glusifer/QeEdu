/// Pure eligibility/copy logic for local notifications (plan §15.2, M20).
/// No plugin, DB, or clock access — fully unit-testable.
class NotificationContent {
  final String title;
  final String body;
  const NotificationContent(this.title, this.body);
}

abstract final class NotificationPlanner {
  /// N-1 daily reminder. Returns null when suppressed (§15.2: nothing due,
  /// nothing new available).
  static NotificationContent? dailyReminder({
    required int dueCount,
    required int newAvailableCount,
    required int weakDueCount,
  }) {
    if (dueCount == 0 && newAvailableCount == 0) return null;

    if (dueCount > 0) {
      final estMin = (dueCount * 20 / 60).ceil();
      var body = '$dueCount questions ready · ~$estMin min';
      if (weakDueCount >= 10) {
        body += ' (including $weakDueCount weak)';
      }
      return NotificationContent('Ready to learn?', body);
    }
    return const NotificationContent(
      'Ready to learn?',
      'Time to learn something new',
    );
  }

  /// N-1 for the days after the next reminder, scheduled in advance: no
  /// counts, because they would be stale by then.
  static NotificationContent dailyReminderGeneric() =>
      const NotificationContent(
        'Ready to learn?',
        'Your daily session is waiting',
      );

  /// N-2 streak-at-risk. Returns null when ineligible (§15.2: streak < 3 or
  /// goal already met today).
  static NotificationContent? streakAtRisk({
    required int currentStreak,
    required bool goalMetToday,
    required int reviewsDoneToday,
    required int dailyGoal,
  }) {
    if (currentStreak < 3) return null;
    if (goalMetToday) return null;
    final remaining = dailyGoal > reviewsDoneToday
        ? dailyGoal - reviewsDoneToday
        : 0;
    return NotificationContent(
      'Streak at risk!',
      'Day $currentStreak of your streak — $remaining reviews to keep it',
    );
  }

  /// N-3 weekly summary (static copy at schedule time).
  static NotificationContent weeklySummary() => const NotificationContent(
    'Weekly Summary',
    'Check out how you did this week!',
  );
}
