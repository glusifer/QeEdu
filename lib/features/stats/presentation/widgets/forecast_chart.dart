import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

/// ST-9: Due forecast chart showing predicted due cards per day for 14 days.
/// Day 0 includes overdue cards.
class ForecastChart extends StatelessWidget {
  final List<ForecastDay> data;

  const ForecastChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.tertiary;
    final gridColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.15,
    );

    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(child: Text(context.l10n.noForecastData)),
      );
    }

    final maxY = data.fold<int>(
      0,
      (max, d) => d.dueCount > max ? d.dueCount : max,
    );
    final niceMaxY = _niceStep(maxY.toDouble());

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: niceMaxY,
          barGroups: data.asMap().entries.map((entry) {
            final i = entry.key;
            final d = entry.value;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: d.dueCount.toDouble(),
                  color: i == 0
                      ? theme
                            .colorScheme
                            .error // Day 0 (today + overdue) highlighted
                      : primaryColor,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value == meta.max) {
                    return Text(
                      value.toInt().toString(),
                      style: theme.textTheme.bodySmall,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= data.length) return const SizedBox.shrink();
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        context.l10n.today,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    );
                  }
                  if (i % 3 != 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '+$i',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: gridColor, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final label = groupIndex == 0
                    ? context.l10n.today
                    : context.l10n.inDaysShort(groupIndex);
                return BarTooltipItem(
                  '${context.l10n.dueCount(rod.toY.toInt())}\n$label',
                  theme.textTheme.bodySmall!.copyWith(color: Colors.white),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  double _niceStep(double maxVal) {
    if (maxVal <= 0) return 10;
    if (maxVal <= 10) return 10;
    if (maxVal <= 20) return 20;
    if (maxVal <= 50) return 50;
    return (maxVal / 10).ceil() * 10.0;
  }
}
