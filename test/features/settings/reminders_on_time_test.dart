import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/features/settings/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

class _Notifications extends SilentNotifications {
  bool onTime = false;

  @override
  Future<bool> canBeOnTime() async => onTime;

  @override
  Future<bool> askToBeOnTime() async => onTime = true;
}

void main() {
  testWidgets('Settings offers reminders on time and reschedules them', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'notifications_enabled': true});
    final db = memoryDb();
    final notifications = _Notifications();
    await pumpOnPhone(
      tester,
      const SettingsScreen(),
      size: const Size(400, 3000),
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        notificationEngineProvider.overrideWithValue(notifications),
      ],
    );
    await settleDb(tester);

    expect(find.textContaining('up to an hour late'), findsOneWidget);
    await tester.tap(find.text('Reminders on time'));
    await settleDb(tester);
    expect(find.text('Reminders come at the minute you set'), findsOneWidget);
    expect(notifications.schedules, 1);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
