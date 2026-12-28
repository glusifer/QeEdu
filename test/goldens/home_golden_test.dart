@Tags(['golden'])
library;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/home/presentation/home_screen.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

import 'golden_clock.dart';

void main() {
  late QeDatabase testDb;

  setUpAll(() {
    testDb = QeDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  tearDownAll(() async {
    await testDb.close();
  });

  testWidgets('HomeScreen matches golden', (WidgetTester tester) async {
    const mockHomeState = HomeState(
      isLoading: false,
      streakCurrent: 12,
      hasArmedFreeze: false,
      reviewsDoneToday: 15,
      dailyGoal: 20,
      xpEarnedToday: 250,
      dueNowCount: 5,
      newAvailableCount: 10,
      weakCount: 2,
      freezeConsumed: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goldenClockOverride,
          dbProvider.overrideWithValue(testDb),
          homeStateProvider.overrideWith(
            (ref) => HomeStateNotifierMock(mockHomeState),
          ),
          packsStreamProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          home: const Scaffold(body: HomeScreen()),
        ),
      ),
    );

    await tester.pump();

    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('home_screen.png'),
    );
  });
}

class HomeStateNotifierMock extends StateNotifier<HomeState>
    with Mock
    implements HomeStateNotifier {
  HomeStateNotifierMock(super.state);

  @override
  Never get clock => throw UnimplementedError();

  @override
  Never get dailyGoalSetting => throw UnimplementedError();

  @override
  Never get db => throw UnimplementedError();
}
