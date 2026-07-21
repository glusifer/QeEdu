import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsService', () {
    test('returns default values when empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);

      expect(service.themeMode, ThemeMode.system);
      expect(service.reduceMotion, false);
      expect(service.dailyGoal, 20);
      expect(service.onboardingCompleted, false);
    });

    test('round-trips themeMode correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);

      await service.setThemeMode(ThemeMode.dark);
      expect(service.themeMode, ThemeMode.dark);

      await service.setThemeMode(ThemeMode.light);
      expect(service.themeMode, ThemeMode.light);
      
      await service.setThemeMode(ThemeMode.system);
      expect(service.themeMode, ThemeMode.system);
    });

    test('round-trips reduceMotion correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);

      await service.setReduceMotion(true);
      expect(service.reduceMotion, true);

      await service.setReduceMotion(false);
      expect(service.reduceMotion, false);
    });

    test('round-trips dailyGoal correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);

      await service.setDailyGoal(25);
      expect(service.dailyGoal, 25);
    });

    test('round-trips onboardingCompleted correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);

      await service.setOnboardingCompleted(true);
      expect(service.onboardingCompleted, true);
    });
  });
}
