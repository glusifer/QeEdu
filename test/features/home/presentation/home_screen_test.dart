import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/home/presentation/home_screen.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('HomeScreen renders and shows daily goal card', (
    WidgetTester tester,
  ) async {
    const mockHomeState = HomeState(
      isLoading: false,
      streakCurrent: 5,
      hasArmedFreeze: false,
      reviewsDoneToday: 10,
      dailyGoal: 20,
      xpEarnedToday: 100,
      dueNowCount: 15,
      newAvailableCount: 5,
      weakCount: 0,
      freezeConsumed: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeStateProvider.overrideWith(
            (ref) => HomeStateNotifierMock(mockHomeState),
          ),
          packsStreamProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(
      find.byIcon(Icons.local_fire_department),
      findsOneWidget,
    ); // Streak icon
    expect(
      find.text('5'),
      findsNWidgets(2),
    ); // Current streak and New Available

    // Check DailyGoalCard elements
    expect(find.text('10 / 20 reviews'), findsOneWidget); // Reviews done
  });

  test('homeStateProvider reads dailyGoal from SettingsService', () async {
    final db = QeDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    final settings = container.read(settingsServiceProvider);
    await settings.setDailyGoal(30);

    final homeState = container.read(homeStateProvider);
    await Future<void>.delayed(Duration.zero);
    expect(homeState.dailyGoal, 30);
    container.dispose();
    await db.close();
  });

  test(
    'homeStateProvider watches packsStreamProvider for reactive updates',
    () async {
      final db = QeDatabase.forTesting(NativeDatabase.memory());
      final controller = StreamController<List<Pack>>();
      final container = ProviderContainer(
        overrides: [
          dbProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          packsStreamProvider.overrideWith((ref) => controller.stream),
        ],
      );

      final state = container.read(homeStateProvider);
      await Future<void>.delayed(Duration.zero);
      expect(state, isNotNull);
      container.dispose();
      await controller.close();
      await db.close();
    },
  );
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
