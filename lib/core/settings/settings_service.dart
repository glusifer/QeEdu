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

  int get dailyGoal => _prefs.getInt(_kDailyGoal) ?? 20;

  Future<void> setDailyGoal(int value) async {
    await _prefs.setInt(_kDailyGoal, value);
  }

  bool get onboardingCompleted =>
      _prefs.getBool(_kOnboardingCompleted) ?? true;

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_kOnboardingCompleted, value);
  }

  // --- Notifications ---

  static const String _kNotificationsEnabled = 'notifications_enabled';
  static const String _kNotificationTime = 'notification_time';
  static const String _kStreakAtRiskEnabled = 'streak_at_risk_enabled';
  static const String _kWeeklySummaryEnabled = 'weekly_summary_enabled';

  bool get notificationsEnabled =>
      _prefs.getBool(_kNotificationsEnabled) ?? false;
  Future<void> setNotificationsEnabled(bool value) async =>
      await _prefs.setBool(_kNotificationsEnabled, value);

  String get notificationTime =>
      _prefs.getString(_kNotificationTime) ?? '19:00';
  Future<void> setNotificationTime(String value) async =>
      await _prefs.setString(_kNotificationTime, value);

  bool get streakAtRiskEnabled =>
      _prefs.getBool(_kStreakAtRiskEnabled) ?? notificationsEnabled;
  Future<void> setStreakAtRiskEnabled(bool value) async =>
      await _prefs.setBool(_kStreakAtRiskEnabled, value);

  bool get weeklySummaryEnabled =>
      _prefs.getBool(_kWeeklySummaryEnabled) ?? false;
  Future<void> setWeeklySummaryEnabled(bool value) async =>
      await _prefs.setBool(_kWeeklySummaryEnabled, value);

  // --- Advanced Config ---
  static const String _kFastThresholdSec = 'fast_threshold_sec';
  static const String _kMaxIntervalDays = 'max_interval_days';
  static const String _kWeakInjectionPct = 'weak_injection_pct';
  static const String _kGentleSteps = 'gentle_steps';
  static const String _kDailyNewLimit = 'daily_new_limit';
  static const String _kSessionSize = 'session_size';
  static const String _kHesitationThresholdSec = 'hesitation_threshold_sec';

  int get dailyNewLimit => _prefs.getInt(_kDailyNewLimit) ?? 10;
  Future<void> setDailyNewLimit(int value) async =>
      await _prefs.setInt(_kDailyNewLimit, value);

  int get sessionSize => _prefs.getInt(_kSessionSize) ?? 20;
  Future<void> setSessionSize(int value) async =>
      await _prefs.setInt(_kSessionSize, value);

  int get hesitationThresholdSec =>
      _prefs.getInt(_kHesitationThresholdSec) ?? 25;

  Future<void> setHesitationThresholdSec(int value) async {
    await _prefs.setInt(_kHesitationThresholdSec, value);
    if (fastThresholdSec >= value) {
      await _prefs.setInt(_kFastThresholdSec, value > 1 ? value - 1 : 1);
    }
  }

  int get fastThresholdSec => _prefs.getInt(_kFastThresholdSec) ?? 6;

  Future<void> setFastThresholdSec(int value) async {
    var effectiveFast = value;
    final currentHesitation = hesitationThresholdSec;
    if (effectiveFast >= currentHesitation) {
      effectiveFast = currentHesitation > 1 ? currentHesitation - 1 : 1;
    }
    await _prefs.setInt(_kFastThresholdSec, effectiveFast);
  }

  /// One-time migration for inverted threshold keys (FR-C1).
  Future<void> migrateIfNeeded() async {
    final rawH = _prefs.getInt(_kHesitationThresholdSec);
    final rawF = _prefs.getInt(_kFastThresholdSec);
    if (rawH != null && rawF != null && rawH < rawF) {
      await _prefs.remove(_kHesitationThresholdSec);
      await _prefs.remove(_kFastThresholdSec);
    }
  }

  int get maxIntervalDays => _prefs.getInt(_kMaxIntervalDays) ?? 36500;
  Future<void> setMaxIntervalDays(int value) async =>
      await _prefs.setInt(_kMaxIntervalDays, value);

  double get weakInjectionPct => _prefs.getDouble(_kWeakInjectionPct) ?? 0.15;
  Future<void> setWeakInjectionPct(double value) async =>
      await _prefs.setDouble(_kWeakInjectionPct, value);

  bool get gentleSteps => _prefs.getBool(_kGentleSteps) ?? true;
  Future<void> setGentleSteps(bool value) async =>
      await _prefs.setBool(_kGentleSteps, value);

  // --- Auto-backup (Phase 6.4) ---
  static const String _kAutoBackupEnabled = 'auto_backup_enabled';
  static const String _kAutoBackupFolder = 'auto_backup_folder';
  static const String _kAutoBackupKeepN = 'auto_backup_keep_n';

  bool get autoBackupEnabled =>
      _prefs.getBool(_kAutoBackupEnabled) ?? false;
  Future<void> setAutoBackupEnabled(bool value) async =>
      await _prefs.setBool(_kAutoBackupEnabled, value);

  String? get autoBackupFolder => _prefs.getString(_kAutoBackupFolder);
  Future<void> setAutoBackupFolder(String? value) async {
    if (value == null) {
      await _prefs.remove(_kAutoBackupFolder);
    } else {
      await _prefs.setString(_kAutoBackupFolder, value);
    }
  }

  int get autoBackupKeepN => _prefs.getInt(_kAutoBackupKeepN) ?? 5;
  Future<void> setAutoBackupKeepN(int value) async =>
      await _prefs.setInt(_kAutoBackupKeepN, value);
}
