import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/widgets/stats_bar_chart.dart';

/// ST-9: Due forecast chart showing predicted due cards per day for 14 days.
/// Day 0 includes overdue cards, so it stands out.
class ForecastChart extends StatelessWidget {
  final List<ForecastDay> data;

  const ForecastChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return StatsBarChart(
      values: [for (final d in data) d.dueCount],
      color: (i) => i == 0 ? colors.error : colors.tertiary,
      label: (i) => switch (i) {
        0 => context.l10n.today,
        _ when i % 3 == 0 => '+$i',
        _ => null,
      },
      tooltip: (i) =>
          '${context.l10n.dueCount(data[i].dueCount)}\n'
          '${i == 0 ? context.l10n.today : context.l10n.inDaysShort(i)}',
      emptyText: context.l10n.noForecastData,
    );
  }
}
