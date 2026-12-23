import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

/// Whether bar [i] of [count] gets a date label: every third bar, counted
/// back from today so the last bar is always labelled and no two labels
/// sit on neighbouring bars ("13/1014/10" before).
bool showActivityDateLabel(int i, int count) => (count - 1 - i) % 3 == 0;

/// ST-8: Activity chart showing reviews/day for the last 14 days.
/// Bar colored qeSuccess (green) when goalMet, else primary.
class ActivityChart extends StatelessWidget {
  final List<DailyStatSummary> data;

  const ActivityChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final successColor = context.qeColors.qeSuccess;
    final gridColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.15,
    );

    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(child: Text(context.l10n.noActivityDataYet)),
      );
    }

    final maxY = data.fold<int>(
      0,
      (max, d) => d.reviewsDone > max ? d.reviewsDone : max,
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
                  toY: d.reviewsDone.toDouble(),
                  color: d.goalMet ? successColor : primaryColor,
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
                  if (!showActivityDateLabel(i, data.length)) {
                    return const SizedBox.shrink();
                  }
                  final key = data[i].dateKey;
                  // Show dd/MM
                  final parts = key.split('-');
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${parts[2]}/${parts[1]}',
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
                return BarTooltipItem(
                  context.l10n.reviewsCount(rod.toY.toInt()),
                  theme.textTheme.bodySmall!.copyWith(color: Colors.white),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Returns a nice max Y value with clean step intervals.
  double _niceStep(double maxVal) {
    if (maxVal <= 0) return 10;
    if (maxVal <= 10) return 10;
    if (maxVal <= 20) return 20;
    if (maxVal <= 50) return 50;
    return (maxVal / 10).ceil() * 10.0;
  }
}
