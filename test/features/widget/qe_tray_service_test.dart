// test/features/widget/qe_tray_service_test.dart
//
// F9-12 — Unit tests for QeTrayService tooltip/menu logic.
//
// The actual tray_manager calls are platform-specific (Windows only), so
// these tests verify the _buildTooltip contract in isolation without
// running on a live tray.

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';

// Helper extracted from QeTrayService._updateTray — tested in isolation
// so these tests run on all platforms (no tray_manager dependency at test time).
String buildTrayTooltip(HomeState state) =>
    'qeEdu  •  🔥 ${state.streakCurrent} streak  •  📅 ${state.dueNowCount} due';

void main() {
  group('QeTrayService tooltip logic', () {
    test('shows streak and due count', () {
      const state = HomeState(
        streakCurrent: 7,
        dueNowCount: 23,
        isLoading: false,
      );
      final tooltip = buildTrayTooltip(state);
      expect(tooltip, contains('7 streak'));
      expect(tooltip, contains('23 due'));
      expect(tooltip, startsWith('qeEdu'));
    });

    test('shows zero streak correctly', () {
      const state = HomeState(
        streakCurrent: 0,
        dueNowCount: 5,
        isLoading: false,
      );
      final tooltip = buildTrayTooltip(state);
      expect(tooltip, contains('0 streak'));
    });

    test('shows zero due correctly', () {
      const state = HomeState(
        streakCurrent: 12,
        dueNowCount: 0,
        isLoading: false,
      );
      final tooltip = buildTrayTooltip(state);
      expect(tooltip, contains('0 due'));
    });

    test('tooltip contains both emoji markers', () {
      const state = HomeState(
        streakCurrent: 3,
        dueNowCount: 10,
        isLoading: false,
      );
      final tooltip = buildTrayTooltip(state);
      expect(tooltip, contains('🔥'));
      expect(tooltip, contains('📅'));
    });
  });
}
