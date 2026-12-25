import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';
import 'package:qe_edu/features/profile/presentation/profile_screen.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/study_db.dart';

/// Home, Stats and Profile follow the database (audit F-06), show an error
/// instead of spinning forever (F-20), and use one level formula (F-10).
void main() {
  late QeDatabase db;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = QeDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> eventually(bool Function() condition) async {
    for (var i = 0; i < 200 && !condition(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(condition(), isTrue);
  }

  Future<void> recordReviewToday() => db.learningDao.recordAnswerStats(
    dateKey: dateKey(DateTime.now()),
    isCorrect: true,
    wasNew: false,
    responseMs: 1000,
    xpEarned: 10,
  );

  test('Home updates after a review is written', () async {
    container.listen(homeStateProvider, (_, _) {});
    await eventually(() => !container.read(homeStateProvider).isLoading);
    expect(container.read(homeStateProvider).reviewsDoneToday, 0);

    await recordReviewToday();

    await eventually(
      () => container.read(homeStateProvider).reviewsDoneToday == 1,
    );
  });

  test('Home offers only the new questions left today (G-01)', () async {
    await seedPack(db, chapters: {'T': 30});
    container.listen(homeStateProvider, (_, _) {});
    await eventually(() => !container.read(homeStateProvider).isLoading);
    // The daily limit is 10 by default.
    expect(container.read(homeStateProvider).newAvailableCount, 10);

    for (var id = 1; id <= 10; id++) {
      await logAnswer(db, id, DateTime.now(), wasNew: true);
    }
    await recordReviewToday();
    await eventually(
      () => container.read(homeStateProvider).newAvailableCount == 0,
    );
  });

  test('Home drops the Continue session once it is finished', () async {
    final id = await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            startedAt: DateTime.now().millisecondsSinceEpoch,
            mode: 'daily',
            state: 'active',
            queueJson: '[]',
          ),
        );
    container.listen(homeStateProvider, (_, _) {});
    await eventually(
      () => container.read(homeStateProvider).activeSessionId == id,
    );

    await (db.update(db.sessions)..where((t) => t.id.equals(id))).write(
      const SessionsCompanion(state: Value('finished')),
    );

    await eventually(
      () => container.read(homeStateProvider).activeSessionId == null,
    );
  });

  test('Stats updates after a review is written', () async {
    container.listen(statsDashboardProvider, (_, _) {});
    await eventually(() => !container.read(statsDashboardProvider).isLoading);
    expect(container.read(statsDashboardProvider).reviewsToday, 0);

    await recordReviewToday();

    await eventually(
      () => container.read(statsDashboardProvider).reviewsToday == 1,
    );
  });

  test('Home shows an error instead of loading forever', () async {
    await db.customStatement('DROP TABLE daily_stats');
    container.listen(homeStateProvider, (_, _) {});

    await eventually(() => container.read(homeStateProvider).error != null);
    expect(container.read(homeStateProvider).isLoading, isFalse);
  });

  test('Stats shows an error instead of loading forever', () async {
    await db.customStatement('DROP TABLE daily_stats');
    container.listen(statsDashboardProvider, (_, _) {});

    await eventually(
      () => container.read(statsDashboardProvider).error != null,
    );
  });

  testWidgets('Profile level uses the spec formula (683 XP is level 2)', (
    tester,
  ) async {
    await tester.runAsync(
      () => db.learningDao.recordAnswerStats(
        dateKey: dateKey(DateTime.now()),
        isCorrect: true,
        wasNew: false,
        responseMs: 1000,
        xpEarned: 683,
      ),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.text('Level 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
