import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/features/stats/presentation/stats_screen.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

void main() {
  testWidgets('StatsScreen renders its tiles correctly', (
    WidgetTester tester,
  ) async {
    const mockStatsState = StatsDashboardState(
      isLoading: false,
      reviewsToday: 42,
      accuracy7d: 0.85,
      streakCurrent: 7,
      streakBest: 14,
      masteredCount: 100,
      weakCount: 5,
      timeStudied7dMs: 3600000, // 1 hour
      lifetimeXp: 5000,
      activityData: [],
      forecastData: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          statsDashboardProvider.overrideWith(
            (ref) => StatsDashboardNotifierMock(mockStatsState),
          ),
        ],
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StatsScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Statistics'), findsWidgets);
    expect(find.text('42'), findsOneWidget); // reviews today
    expect(find.text('85%'), findsOneWidget); // accuracy
    expect(find.text('7'), findsOneWidget); // streak
    expect(find.text('14'), findsOneWidget); // best streak
    expect(find.text('100'), findsOneWidget); // mastered
    expect(find.text('5'), findsOneWidget); // weak
    expect(find.text('1h 0m'), findsOneWidget); // time studied
    expect(find.text('5000'), findsOneWidget); // lifetime xp
  });
}

class StatsDashboardNotifierMock extends StateNotifier<StatsDashboardState>
    with Mock
    implements StatsDashboardNotifier {
  StatsDashboardNotifierMock(super.state);

  @override
  Never get clock => throw UnimplementedError();

  @override
  Never get repo => throw UnimplementedError();
}
