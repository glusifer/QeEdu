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
}
