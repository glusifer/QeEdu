import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';
import 'package:qe_edu/features/import/presentation/import_wizard_screen.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/app_localizations_en.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _csv(int version, List<String> rows) =>
    '''
# schema: qe-csv/1
# pack_id: iso-9001
# title: ISO 9001
# version: $version
# language: en
id,type,question,option_a,option_b,correct,explanation,topic
${rows.map((r) => '$r,A,B,A,Because,Audits').join('\n')}''';

/// Importing a pack that is already installed shows what changes and says the
/// learner's data stays (audit C-01).
void main() {
  late QeDatabase db;
  late SharedPreferences prefs;
  late Directory temp;
  late SafetyBackupService safety;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('import_update_test');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = QeDatabase.forTesting(NativeDatabase.memory());
    safety = SafetyBackupService(
      db,
      const SystemClock(),
      folder: Directory('${temp.path}/safety'),
      tempDir: temp,
    );
    final v2 = await PackCsvParser().parseString(
      _csv(2, ['q1,single,One', 'q2,single,Two', 'q3,single,Three']),
    );
    await ImportRepository(db, const SystemClock()).writeNewPack(v2);
  });

  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  /// Lets real file and database work run until [done], for at most 30 s. How
  /// long an update takes depends on the machine, so no fixed delay is safe.
  Future<void> waitFor(
    WidgetTester tester,
    Future<bool> Function() done,
  ) async {
    final watch = Stopwatch()..start();
    while (watch.elapsed < const Duration(seconds: 30)) {
      if ((await tester.runAsync(done))!) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<ProviderContainer> openPreview(
    WidgetTester tester,
    String csv, {
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    final container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        safetyBackupProvider.overrideWithValue(safety),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          locale: locale,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            child: const ImportWizardScreen(),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => container
          .read(importProvider.notifier)
          .parseContent(csv, AppLocalizationsEn()),
    );
    await tester.pump();
    return container;
  }

  testWidgets('shows what the update changes, then applies it', (tester) async {
    await openPreview(
      tester,
      _csv(3, ['q1,single,One', 'q2,single,Second', 'q4,single,Four']),
    );

    expect(find.text('1 new question'), findsOneWidget);
    expect(find.text('1 changed question'), findsOneWidget);
    expect(find.text('1 removed question'), findsOneWidget);
    expect(find.textContaining('are kept'), findsOneWidget);
    expect(find.textContaining('older'), findsNothing);

    await tester.tap(find.text('Update pack'));
    await waitFor(
      tester,
      () async => find.text('Import Successful!').evaluate().isNotEmpty,
    );

    expect(find.text('Import Successful!'), findsOneWidget);
    expect(find.text('Undo update'), findsOneWidget);
    expect(await tester.runAsync(safety.list), hasLength(1));
    final questions = await tester.runAsync(
      () => db.select(db.questions).get(),
    );
    expect(
      {for (final q in questions!) q.questionUid: '${q.stem} ${q.isActive}'},
      {
        'q1': 'One true',
        'q2': 'Second true',
        'q3': 'Three false',
        'q4': 'Four true',
      },
    );
  });

  testWidgets('an update finishes when the learner leaves the screen', (
    tester,
  ) async {
    await openPreview(tester, _csv(3, ['q1,single,Reworded']));

    await tester.tap(find.text('Update pack'));
    await tester.pumpWidget(const SizedBox());
    Future<int> version() async =>
        (await db.select(db.packs).getSingle()).version;
    await waitFor(tester, () async => await version() == 3);

    expect(tester.takeException(), isNull);
    expect(await tester.runAsync(version), 3);
  });

  testWidgets('says when the file is older or changes nothing', (tester) async {
    await openPreview(
      tester,
      _csv(1, ['q1,single,One', 'q2,single,Two', 'q3,single,Three']),
    );

    expect(find.textContaining('older'), findsOneWidget);
    expect(find.textContaining('are the same'), findsOneWidget);
  });

  testWidgets('fits a phone in every language at 200 % text', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final locale in AppLocalizations.supportedLocales) {
      final container = await openPreview(
        tester,
        _csv(3, ['q1,single,One', 'q2,single,Second', 'q4,single,Four']),
        locale: locale,
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
      await tester.pumpWidget(const SizedBox());
      container.dispose();
    }
  });
}
