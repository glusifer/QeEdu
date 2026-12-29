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
import 'package:qe_edu/features/home/presentation/widgets/continue_list.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/library_screen.dart';
import 'package:qe_edu/features/profile/presentation/profile_screen.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/features/stats/presentation/stats_screen.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

import 'golden_clock.dart';

void main() {
  late QeDatabase testDb;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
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

  Widget buildTabWrapper({required Widget screen, required int selectedIndex}) {
    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_filled),
        label: 'Home',
      ),
      NavigationDestination(icon: Icon(Icons.library_books), label: 'Library'),
      NavigationDestination(icon: Icon(Icons.insights), label: 'Stats'),
      NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
    ];

    return MaterialApp(
      theme: QeTheme.lightTheme,
      localizationsDelegates: qeLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: screen,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          destinations: destinations,
        ),
      ),
    );
  }

  const mockHomeState = HomeState(
    isLoading: false,
    streakCurrent: 5,
    hasArmedFreeze: false,
    reviewsDoneToday: 12,
    dailyGoal: 20,
    xpEarnedToday: 180,
    dueNowCount: 8,
    newAvailableCount: 15,
    weakCount: 3,
    freezeConsumed: false,
  );

  const mockStatsState = StatsDashboardState(
    isLoading: false,
    reviewsToday: 12,
    lifetimeReviews: 450,
    accuracy7d: 88.5,
    accuracy30d: 91.2,
    streakCurrent: 5,
    streakBest: 14,
    timeStudied7dMs: 3600000,
    masteredCount: 42,
    weakCount: 3,
    xpToday: 180,
    lifetimeXp: 1250,
    activityData: [],
    forecastData: [],
  );

  const mockPack = Pack(
    id: 1,
    packUid: 'api-570-v1',
    title: 'API 570 - Piping Inspection',
    certification: 'API 570',
    version: 1,
    schemaVersion: 1,
    language: 'en',
    author: 'Antigravity Lead Engineer',
    description:
        'Inspection, repair, alteration, and rerating of in-service piping systems.',
    sourceFile: 'api570.csv',
    questionCount: 150,
    isArchived: false,
    isPaused: false,
    importedAt: 1700000000000,
    updatedAt: 1700000000000,
    overview: 'API 570 Certification Prep',
  );

  testWidgets('Generate screenshot 01_home', (tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goldenClockOverride,
          dbProvider.overrideWithValue(testDb),
          homeStateProvider.overrideWith(
            (ref) => HomeStateNotifierMock(mockHomeState),
          ),
          packsToContinueProvider.overrideWith((ref) => [mockPack]),
        ],
        child: buildTabWrapper(screen: const HomeScreen(), selectedIndex: 0),
      ),
    );
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01_home.png'),
    );
  });

  testWidgets('Generate screenshot 02_library', (tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goldenClockOverride,
          dbProvider.overrideWithValue(testDb),
          packsStreamProvider.overrideWith((ref) => Stream.value([mockPack])),
        ],
        child: buildTabWrapper(screen: const LibraryScreen(), selectedIndex: 1),
      ),
    );
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02_library.png'),
    );
  });

  testWidgets('Generate screenshot 03_stats', (tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goldenClockOverride,
          dbProvider.overrideWithValue(testDb),
          statsDashboardProvider.overrideWith(
            (ref) => StatsDashboardNotifierMock(mockStatsState),
          ),
        ],
        child: buildTabWrapper(screen: const StatsScreen(), selectedIndex: 2),
      ),
    );
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03_stats.png'),
    );
  });

  testWidgets('Generate screenshot 04_profile', (tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goldenClockOverride,
          dbProvider.overrideWithValue(testDb),
          statsDashboardProvider.overrideWith(
            (ref) => StatsDashboardNotifierMock(mockStatsState),
          ),
        ],
        child: buildTabWrapper(screen: const ProfileScreen(), selectedIndex: 3),
      ),
    );
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04_profile.png'),
    );
  });
}

class HomeStateNotifierMock extends StateNotifier<HomeState>
    with Mock
    implements HomeStateNotifier {
  HomeStateNotifierMock(super.state);
}

class StatsDashboardNotifierMock extends StateNotifier<StatsDashboardState>
    with Mock
    implements StatsDashboardNotifier {
  StatsDashboardNotifierMock(super.state);
}
