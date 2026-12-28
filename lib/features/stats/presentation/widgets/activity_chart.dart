import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/widgets/stats_bar_chart.dart';

/// ST-8: Activity chart showing reviews/day for the last 14 days.
/// Bar colored qeSuccess (green) when goalMet, else primary.
class ActivityChart extends StatelessWidget {
  final List<DailyStatSummary> data;

  const ActivityChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) => StatsBarChart(
    values: [for (final d in data) d.reviewsDone],
    color: (i) => data[i].goalMet
        ? context.qeColors.qeSuccess
        : Theme.of(context).colorScheme.primary,
    label: (i) => showBarLabel(i, data.length)
        ? context.shortDate(DateTime.parse(data[i].dateKey))
        : null,
    tooltip: (i) =>
        '${context.l10n.reviewsCount(data[i].reviewsDone)}\n'
        '${context.shortDate(DateTime.parse(data[i].dateKey))}',
    emptyText: context.l10n.noActivityDataYet,
  );
}
