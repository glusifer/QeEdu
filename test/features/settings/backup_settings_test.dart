import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/backup/presentation/backup_providers.dart';
import 'package:qe_edu/features/settings/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  late Directory root;
  late QeDatabase db;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('backup_settings_test');
    SharedPreferences.setMockInitialValues({'auto_backup_enabled': true});
    db = memoryDb();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => root.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  tearDown(() => root.delete(recursive: true));

  Future<void> openSettings(WidgetTester tester, String publicFolder) async {
    await pumpOnPhone(
      tester,
      const SettingsScreen(),
      // Tall enough to build every row.
      size: const Size(400, 3000),
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        publicBackupFolderProvider.overrideWithValue(publicFolder),
      ],
    );
    await settleDb(tester);
  }

  testWidgets('Create Backup saves a file on the phone', (tester) async {
    final folder = p.join(root.path, 'Download', 'QeEdu');
    await openSettings(tester, folder);

    await tester.tap(find.text('Create Backup'));
    await settleDb(tester);
    await tester.tap(find.text('Save to this phone'));
    await settleDb(tester, rounds: 60);

    expect(find.text('Backup saved in $folder'), findsOneWidget);
    expect(Directory(folder).listSync().map((e) => p.basename(e.path)), [
      matches(r'^qeedu_backup_.*\.qebackup$'),
    ]);
    // Not left behind a second time in the temporary folder.
    expect(root.listSync().where((e) => e.path.endsWith('.qebackup')), isEmpty);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
