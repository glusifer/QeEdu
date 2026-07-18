import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Typed facade over SharedPreferences for app settings.
class SettingsService {
  final SharedPreferences _prefs;

  const SettingsService(this._prefs);

  static const String _kThemeMode = 'theme_mode';
  static const String _kReduceMotion = 'reduce_motion';
  static const String _kDailyGoal = 'daily_goal';
  static const String _kOnboardingCompleted = 'onboarding_completed';

  ThemeMode get themeMode {
    final value = _prefs.getString(_kThemeMode);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = mode.toString().split('.').last;
    await _prefs.setString(_kThemeMode, value);
  }

  bool get reduceMotion => _prefs.getBool(_kReduceMotion) ?? false;

  Future<void> setReduceMotion(bool value) async {
    await _prefs.setBool(_kReduceMotion, value);
  }

  int get dailyGoal => _prefs.getInt(_kDailyGoal) ?? 10;

  Future<void> setDailyGoal(int value) async {
    await _prefs.setInt(_kDailyGoal, value);
  }

  bool get onboardingCompleted => _prefs.getBool(_kOnboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_kOnboardingCompleted, value);
  }

  // --- Notifications ---
  
  static const String _kNotificationsEnabled = 'notifications_enabled';
  static const String _kNotificationTime = 'notification_time';
  static const String _kStreakAtRiskEnabled = 'streak_at_risk_enabled';
  static const String _kWeeklySummaryEnabled = 'weekly_summary_enabled';

  bool get notificationsEnabled => _prefs.getBool(_kNotificationsEnabled) ?? false;
  Future<void> setNotificationsEnabled(bool value) async => await _prefs.setBool(_kNotificationsEnabled, value);

  String get notificationTime => _prefs.getString(_kNotificationTime) ?? '19:00';
  Future<void> setNotificationTime(String value) async => await _prefs.setString(_kNotificationTime, value);

  bool get streakAtRiskEnabled => _prefs.getBool(_kStreakAtRiskEnabled) ?? notificationsEnabled;
  Future<void> setStreakAtRiskEnabled(bool value) async => await _prefs.setBool(_kStreakAtRiskEnabled, value);

  bool get weeklySummaryEnabled => _prefs.getBool(_kWeeklySummaryEnabled) ?? false;
  Future<void> setWeeklySummaryEnabled(bool value) async => await _prefs.setBool(_kWeeklySummaryEnabled, value);
}
