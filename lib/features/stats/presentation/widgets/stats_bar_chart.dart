import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Whether bar [i] of [count] gets a label: every [every]th bar, counted back
/// from the last, so no two labels run into each other ("13/1014/10" before).
bool showBarLabel(int i, int count, {int every = 3}) =>
    (count - 1 - i) % every == 0;

/// The bar chart of all statistics screens.
class StatsBarChart extends StatelessWidget {
  final List<int> values;
  final Color Function(int i) color;

  /// The text under a bar, or null for none.
  final String? Function(int i) label;

  /// The text of the bubble shown while a bar is touched.
  final String Function(int i) tooltip;
  final double barWidth;

  /// Shown instead of a chart without bars.
  final String emptyText;

  const StatsBarChart({
    super.key,
    required this.values,
    required this.color,
    required this.label,
    required this.tooltip,
    required this.emptyText,
    this.barWidth = 14,
  });

  static const double height = 200;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(child: Text(emptyText, textAlign: TextAlign.center)),
      );
    }
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(fontSize: 10);
    // The labels share a fixed width, so they can only grow a little.
    final labelScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 1.3);
    const hidden = AxisTitles();

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: _niceMax(values.reduce((a, b) => a > b ? a : b)),
          barGroups: [
            for (final (i, value) in values.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: value.toDouble(),
                    color: color(i),
                    width: barWidth,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) =>
                    value == 0 || value == meta.max
                    ? Text(
                        '${value.toInt()}',
                        style: theme.textTheme.bodySmall,
                        textScaler: labelScaler,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  final text = i < 0 || i >= values.length ? null : label(i);
                  if (text == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      text,
                      style: labelStyle,
                      textScaler: labelScaler,
                    ),
                  );
                },
              ),
            ),
            topTitles: hidden,
            rightTitles: hidden,
          ),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.15),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, i, rod, _) => BarTooltipItem(
                tooltip(i),
                theme.textTheme.bodySmall!.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The top of the scale: a round number at or above [max].
  static double _niceMax(int max) => switch (max) {
    <= 10 => 10,
    <= 20 => 20,
    <= 50 => 50,
    _ => (max / 10).ceil() * 10,
  };
}
