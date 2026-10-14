import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/notifications/domain/notification_planner.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('NotificationPlanner.dailyReminder', () {
    test('suppressed when dueCount == 0 and newAvailableCount == 0', () {
      final content = NotificationPlanner.dailyReminder(
        l10n,
        dueCount: 0,
        newAvailableCount: 0,
        weakDueCount: 0,
      );
      expect(content, isNull);
    });

    test(
      'renders new intake message when dueCount == 0 and newAvailableCount > 0',
      () {
        final content = NotificationPlanner.dailyReminder(
          l10n,
          dueCount: 0,
          newAvailableCount: 5,
          weakDueCount: 0,
        );
        expect(content, isNotNull);
        expect(content!.title, equals('Ready to learn?'));
        expect(content.body, equals('Time to learn something new'));
      },
    );

    test('renders due questions count and estimated time', () {
      final content = NotificationPlanner.dailyReminder(
        l10n,
        dueCount: 15,
        newAvailableCount: 0,
        weakDueCount: 2,
      );
      expect(content, isNotNull);
      expect(content!.title, equals('Ready to learn?'));
      expect(content.body, equals('15 questions ready · ~5 min'));
    });

    test('includes weak nudge when weakDueCount >= 10', () {
      final content = NotificationPlanner.dailyReminder(
        l10n,
        dueCount: 20,
        newAvailableCount: 0,
        weakDueCount: 12,
      );
      expect(content, isNotNull);
      expect(content!.body, contains('(including 12 weak)'));
    });
  });

  group('NotificationPlanner.streakAtRisk', () {
    test('ineligible when currentStreak < 3', () {
      final content = NotificationPlanner.streakAtRisk(
        l10n,
        currentStreak: 2,
        goalMetToday: false,
        reviewsDoneToday: 5,
        dailyGoal: 20,
      );
      expect(content, isNull);
    });

    test('ineligible when goalMetToday is true', () {
      final content = NotificationPlanner.streakAtRisk(
        l10n,
        currentStreak: 5,
        goalMetToday: true,
        reviewsDoneToday: 20,
        dailyGoal: 20,
      );
      expect(content, isNull);
    });

    test(
      'returns notification content with remaining reviews count when streak >= 3 and goalNotMet',
      () {
        final content = NotificationPlanner.streakAtRisk(
          l10n,
          currentStreak: 7,
          goalMetToday: false,
          reviewsDoneToday: 12,
          dailyGoal: 20,
        );
        expect(content, isNotNull);
        expect(content!.title, equals('Streak at risk!'));
        expect(
          content.body,
          equals('Day 7 of your streak — 8 reviews to keep it'),
        );
      },
    );

    test('a single remaining review is singular', () {
      final content = NotificationPlanner.streakAtRisk(
        l10n,
        currentStreak: 4,
        goalMetToday: false,
        reviewsDoneToday: 19,
        dailyGoal: 20,
      );
      expect(
        content!.body,
        equals('Day 4 of your streak — 1 review to keep it'),
      );
    });
  });

  group('NotificationPlanner.dailyReminderGeneric', () {
    test('returns count-free copy', () {
      final content = NotificationPlanner.dailyReminderGeneric(l10n);
      expect(content.title, equals('Ready to learn?'));
      expect(content.body, equals('Your daily session is waiting'));
    });
  });

  group('NotificationPlanner.weeklySummary', () {
    test('returns static summary copy', () {
      final content = NotificationPlanner.weeklySummary(l10n);
      expect(content.title, equals('Weekly Summary'));
      expect(content.body, equals('Check out how you did this week!'));
    });
  });
}
