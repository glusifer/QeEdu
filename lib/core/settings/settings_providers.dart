import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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

class DailyGoalNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(settingsServiceProvider).dailyGoal;

  Future<void> updateGoal(int value) async {
    await ref.read(settingsServiceProvider).setDailyGoal(value);
    state = value;
    ref.read(settingsRevisionProvider.notifier).bump();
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

/// Goes up whenever a setting is written. [SettingsService] doesn't announce
/// changes, so whatever reads it directly has to watch this.
class SettingsRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final settingsRevisionProvider =
    NotifierProvider<SettingsRevisionNotifier, int>(
      SettingsRevisionNotifier.new,
    );
