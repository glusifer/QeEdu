import 'package:qe_edu/l10n/app_localizations.dart';

/// Pure eligibility/copy logic for local notifications (plan §15.2, M20).
/// No plugin, DB, or clock access — fully unit-testable. Copy comes from
/// [AppLocalizations] so notifications follow the device language (F-27).
class NotificationContent {
  final String title;
  final String body;
  const NotificationContent(this.title, this.body);
}

abstract final class NotificationPlanner {
  /// N-1 daily reminder. Returns null when suppressed (§15.2: nothing due,
  /// nothing new available).
  static NotificationContent? dailyReminder(
    AppLocalizations l10n, {
    required int dueCount,
    required int newAvailableCount,
    required int weakDueCount,
  }) {
    if (dueCount == 0 && newAvailableCount == 0) return null;

    if (dueCount > 0) {
      final estMin = (dueCount * 20 / 60).ceil();
      final body = weakDueCount >= 10
          ? l10n.notifDueQuestionsWithWeakBody(dueCount, estMin, weakDueCount)
          : l10n.notifDueQuestionsBody(dueCount, estMin);
      return NotificationContent(l10n.notifReadyToLearnTitle, body);
    }
    return NotificationContent(
      l10n.notifReadyToLearnTitle,
      l10n.notifNewMaterialBody,
    );
  }

  /// N-1 for the days after the next reminder, scheduled in advance: no
  /// counts, because they would be stale by then.
  static NotificationContent dailyReminderGeneric(AppLocalizations l10n) =>
      NotificationContent(
        l10n.notifReadyToLearnTitle,
        l10n.notifDailySessionWaitingBody,
      );

  /// N-2 streak-at-risk. Returns null when ineligible (§15.2: streak < 3 or
  /// goal already met today).
  static NotificationContent? streakAtRisk(
    AppLocalizations l10n, {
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
      l10n.notifStreakAtRiskTitle,
      l10n.notifStreakAtRiskBody(currentStreak, remaining),
    );
  }

  /// N-3 weekly summary (static copy at schedule time).
  static NotificationContent weeklySummary(AppLocalizations l10n) =>
      NotificationContent(l10n.weeklySummary, l10n.notifWeeklySummaryBody);
}
