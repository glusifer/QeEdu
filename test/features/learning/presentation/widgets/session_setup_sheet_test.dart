import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/pump_app.dart';

void main() {
  Future<void> pumpSheet(WidgetTester tester, {int? available}) async {
    SharedPreferences.setMockInitialValues({'session_size': 30});
    final prefs = await SharedPreferences.getInstance();
    await pumpOnPhone(
      tester,
      Scaffold(
        body: SessionSetupSheet(mode: 'weak', maxAvailable: available),
      ),
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
  }

  testWidgets('starts from the session size in Settings', (tester) async {
    await pumpSheet(tester);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('steps through multiples of five and stops at both ends (O-18)', (
    tester,
  ) async {
    await pumpSheet(tester, available: 12);
    final fewer = find.byIcon(Icons.remove_circle_outline);
    final more = find.byIcon(Icons.add_circle_outline);
    Future<void> tapAndExpect(Finder button, List<int> sizes) async {
      for (final size in sizes) {
        await tester.tap(button);
        await tester.pump();
        expect(find.text('$size'), findsOneWidget);
      }
    }

    expect(find.text('12'), findsOneWidget);
    // The last one: a tap at the end changes nothing.
    await tapAndExpect(fewer, [10, 5, 1, 1]);
    await tapAndExpect(more, [5, 10, 12, 12]);
  });
}
