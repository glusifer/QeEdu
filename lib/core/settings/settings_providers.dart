import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_service.dart';

/// Provider for the initialized SharedPreferences instance.
/// Must be overridden in ProviderScope at startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Provider for the SettingsService.
final settingsServiceProvider = Provider<SettingsService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsService(prefs);
});

/// Notifier for ThemeMode to allow reactive UI updates.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(settingsServiceProvider).themeMode;
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    await ref.read(settingsServiceProvider).setThemeMode(mode);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Notifier for ReduceMotion to allow reactive UI updates.
class ReduceMotionNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(settingsServiceProvider).reduceMotion;
  }

  Future<void> updateReduceMotion(bool value) async {
    await ref.read(settingsServiceProvider).setReduceMotion(value);
    state = value;
  }
}

final reduceMotionProvider = NotifierProvider<ReduceMotionNotifier, bool>(
  ReduceMotionNotifier.new,
);

/// Notifier for Onboarding completion status.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(settingsServiceProvider).onboardingCompleted;
  }

  Future<void> completeOnboarding() async {
    await ref.read(settingsServiceProvider).setOnboardingCompleted(true);
    state = true;
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

class DailyGoalNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(settingsServiceProvider).dailyGoal;

  Future<void> updateGoal(int value) async {
    await ref.read(settingsServiceProvider).setDailyGoal(value);
    state = value;
  }
}

final dailyGoalProvider = NotifierProvider<DailyGoalNotifier, int>(
  DailyGoalNotifier.new,
);

class NotificationsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsServiceProvider).notificationsEnabled;

  Future<void> update(bool value) async {
    await ref.read(settingsServiceProvider).setNotificationsEnabled(value);
    state = value;
  }
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsEnabledNotifier, bool>(
      NotificationsEnabledNotifier.new,
    );

class NotificationTimeNotifier extends Notifier<String> {
  @override
  String build() => ref.watch(settingsServiceProvider).notificationTime;

  Future<void> updateTime(String value) async {
    await ref.read(settingsServiceProvider).setNotificationTime(value);
    state = value;
  }
}

final notificationTimeProvider =
    NotifierProvider<NotificationTimeNotifier, String>(
      NotificationTimeNotifier.new,
    );

class StreakAtRiskEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsServiceProvider).streakAtRiskEnabled;

  Future<void> update(bool value) async {
    await ref.read(settingsServiceProvider).setStreakAtRiskEnabled(value);
    state = value;
  }
}

final streakAtRiskEnabledProvider =
    NotifierProvider<StreakAtRiskEnabledNotifier, bool>(
      StreakAtRiskEnabledNotifier.new,
    );

class WeeklySummaryEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsServiceProvider).weeklySummaryEnabled;

  Future<void> update(bool value) async {
    await ref.read(settingsServiceProvider).setWeeklySummaryEnabled(value);
    state = value;
  }
}

final weeklySummaryEnabledProvider =
    NotifierProvider<WeeklySummaryEnabledNotifier, bool>(
      WeeklySummaryEnabledNotifier.new,
    );

class SettingsRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final settingsRevisionProvider =
    NotifierProvider<SettingsRevisionNotifier, int>(
      SettingsRevisionNotifier.new,
    );

// Advanced configs
final dailyNewLimitProvider = StateProvider<int>(
  (ref) => ref.watch(settingsServiceProvider).dailyNewLimit,
);
final sessionSizeProvider = StateProvider<int>(
  (ref) => ref.watch(settingsServiceProvider).sessionSize,
);
final hesitationThresholdSecProvider = StateProvider<int>(
  (ref) => ref.watch(settingsServiceProvider).hesitationThresholdSec,
);
final fastThresholdSecProvider = StateProvider<int>(
  (ref) => ref.watch(settingsServiceProvider).fastThresholdSec,
);
final maxIntervalDaysProvider = StateProvider<int>(
  (ref) => ref.watch(settingsServiceProvider).maxIntervalDays,
);
final weakInjectionPctProvider = StateProvider<double>(
  (ref) => ref.watch(settingsServiceProvider).weakInjectionPct,
);
final gentleStepsProvider = StateProvider<bool>(
  (ref) => ref.watch(settingsServiceProvider).gentleSteps,
);

/// Provides the SrsConfig populated from user settings.
final srsConfigProvider = Provider<SrsConfig>((ref) {
  final prefs = ref.watch(settingsServiceProvider);
  return SrsConfig(
    dailyGoalReviews: prefs.dailyGoal,
    dailyNewLimit: prefs.dailyNewLimit,
    sessionSize: prefs.sessionSize,
    hesitationThresholdMs: prefs.hesitationThresholdSec * 1000,
    fastThresholdMs: prefs.fastThresholdSec * 1000,
    maxIntervalDays: prefs.maxIntervalDays,
    weakInjectionPct: (prefs.weakInjectionPct * 100).toInt(),
  );
});
