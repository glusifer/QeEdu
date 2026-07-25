import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/settings/settings_providers.dart'
    hide srsConfigProvider;
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/learning_providers.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsService', () {
    test(
      'returns default values when empty (FR-C1 & FR-H3: hesitation=25s, fast=6s, maxInterval=36500, dailyNew=10, gentle=true)',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final service = SettingsService(prefs);

        expect(service.themeMode, ThemeMode.system);
        expect(service.reduceMotion, false);
        expect(service.dailyGoal, 20);
        expect(service.onboardingCompleted, false);
        expect(service.hesitationThresholdSec, 25);
        expect(service.fastThresholdSec, 6);
        expect(service.maxIntervalDays, 36500);
        expect(service.dailyNewLimit, 10);
        expect(service.gentleSteps, true);
      },
    );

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

    test('enforces fast < hesitation invariant on setters (FR-C1)', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);

      // Set hesitation to 10s
      await service.setHesitationThresholdSec(10);
      expect(service.hesitationThresholdSec, 10);
      expect(service.fastThresholdSec, 6); // fast is 6 < 10

      // Attempt to set fast to 15s (>= 10s) -> should clamp to 9s (10 - 1)
      await service.setFastThresholdSec(15);
      expect(service.fastThresholdSec, 9);
      expect(service.fastThresholdSec < service.hesitationThresholdSec, isTrue);

      // Setting hesitation to 5s (<= fast 9s) -> clamps fast to 4s
      await service.setHesitationThresholdSec(5);
      expect(service.hesitationThresholdSec, 5);
      expect(service.fastThresholdSec, 4);
      expect(service.fastThresholdSec < service.hesitationThresholdSec, isTrue);
    });

    test(
      'migrateIfNeeded removes inverted stored threshold keys (FR-C1)',
      () async {
        SharedPreferences.setMockInitialValues({
          'hesitation_threshold_sec': 5,
          'fast_threshold_sec': 10,
        });
        final prefs = await SharedPreferences.getInstance();
        final service = SettingsService(prefs);

        await service.migrateIfNeeded();

        // Inverted keys should be removed, falling back to new defaults (25s and 6s)
        expect(service.hesitationThresholdSec, 25);
        expect(service.fastThresholdSec, 6);
      },
    );

    test(
      'fresh prefs -> SrsConfig built via provider grades 15s correct answer as good (FR-C1)',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );

        final config = container.read(srsConfigProvider);
        final deriver = GradeDeriver(config);

        const beforeState = ReviewSnapshot(
          srsState: SrsState.review,
          ease: 2.5,
          intervalDays: 1,
          consecutiveCorrect: 1,
        );

        // 15,000 ms (15 s) is <= 25,000 ms hesitation threshold -> must grade GOOD!
        final grade = deriver.deriveGrade(
          isCorrect: true,
          responseMs: 15000,
          beforeState: beforeState,
        );

        expect(grade, Grade.good);
      },
    );
  });
}
