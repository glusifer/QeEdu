import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/heatmap_screen.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/features/stats/presentation/retention_screen.dart';
import 'package:qe_edu/features/stats/presentation/velocity_screen.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

class _CountingStats extends StatsRepository {
  int loads = 0;
  bool fails = false;

  _CountingStats() : super(memoryDb(), const SystemClock());

  Future<T> _load<T>(T value) async {
    loads++;
    if (fails) throw StateError('disk');
    return value;
  }

  @override
  Future<RetentionData> getRetention(int days) => _load(
    const RetentionData(
      matureRate: 0.9,
      matureCount: 40,
      youngRate: null,
      youngCount: 2,
    ),
  );

  @override
  Future<List<HeatmapDay>> getHeatmapData() => _load(const []);

  @override
  Future<List<DailyStatSummary>> getNewPerDay(int days) => _load(const []);

  @override
  Future<List<WeeklyVelocity>> getLearningVelocity(int weeks) => _load([
    for (var week = 0; week < 12; week++)
      WeeklyVelocity(monday: DateTime(2026, 1, 5 + week * 7), count: week),
  ]);
}

void main() {
  for (final (name, screen, queries) in [
    ('retention', const RetentionScreen(), 1),
    ('heatmap', const HeatmapScreen(), 1),
    ('velocity', const VelocityScreen(), 2),
  ]) {
    testWidgets('$name loads once, however often it is drawn (C-34)', (
      tester,
    ) async {
      final stats = _CountingStats();
      final overrides = [statsRepositoryProvider.overrideWithValue(stats)];
      await pumpOnPhone(tester, screen, overrides: overrides);
      await tester.pump();
      // A theme change, the keyboard or a rotation draws the screen again.
      tester.view.physicalSize = const Size(780, 360);
      await tester.pump();
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      await tester.pump();
      tester.element(find.byWidget(screen)).markNeedsBuild();
      await tester.pump();
      expect(stats.loads, queries);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a failed load says so and can be tried again (C-34)', (
    tester,
  ) async {
    final stats = _CountingStats()..fails = true;
    await pumpOnPhone(
      tester,
      const RetentionScreen(),
      overrides: [statsRepositoryProvider.overrideWithValue(stats)],
    );
    await tester.pump();
    stats.fails = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.text('90.0%'), findsOneWidget);
    expect(find.text('Insufficient data'), findsOneWidget);
  });

  testWidgets('weeks are labelled with the day they start (O-20)', (
    tester,
  ) async {
    await pumpOnPhone(
      tester,
      const VelocityScreen(),
      locale: const Locale('de'),
      overrides: [statsRepositoryProvider.overrideWithValue(_CountingStats())],
    );
    await tester.pump();
    expect(find.text('23. März'), findsOneWidget);
    expect(find.textContaining('W1'), findsNothing);
  });
}
