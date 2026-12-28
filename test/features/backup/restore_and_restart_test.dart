import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';
import 'package:qe_edu/features/backup/presentation/restore_and_restart.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  testWidgets('a restore that failed midway restarts the app instead of '
      'leaving it on a closed database (G-05)', (tester) async {
    var starts = 0;
    final db = memoryDb();
    await tester.pumpWidget(
      AppRestartScope(
        createContainer: () {
          starts++;
          return ProviderContainer(
            overrides: [dbProvider.overrideWithValue(db)],
          );
        },
        child: MaterialApp(
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                // There are no app folders in a test, so this can't succeed.
                onPressed: () => restoreBackup(context, File('x.qebackup')),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await settleDb(tester);
    expect(starts, 1);
    await tester.tap(find.text('Restart app'));
    await settleDb(tester);
    expect(starts, 2);
    expect(find.text('go'), findsOneWidget);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
