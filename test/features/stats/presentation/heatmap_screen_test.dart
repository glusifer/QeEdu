import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/heatmap_screen.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

import '../../../support/pump_app.dart';

class _TwoWeeks implements StatsRepository {
  @override
  Future<List<HeatmapDay>> getHeatmapData() async => [
    for (var day = 4; day < 18; day++)
      HeatmapDay(
        dateKey: '2026-03-${'$day'.padLeft(2, '0')}',
        weekday: DateTime(2026, 3, day).weekday,
        reviewsDone: day,
      ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the weekday names stand beside their own days', (tester) async {
    await pumpOnPhone(
      tester,
      const HeatmapScreen(),
      overrides: [statsRepositoryProvider.overrideWithValue(_TwoWeeks())],
    );
    await tester.pumpAndSettle();

    for (final (name, date) in [
      ('Mon', 'Mar 9, 2026'),
      ('Wed', 'Mar 11, 2026'),
      ('Fri', 'Mar 13, 2026'),
    ]) {
      final label = tester.getCenter(find.text(name)).dy;
      final day = tester
          .getCenter(
            find.byWidgetPredicate(
              (w) => w is Tooltip && (w.message ?? '').contains(date),
            ),
          )
          .dy;
      expect(label, closeTo(day, 4), reason: name);
    }
  });
}
