import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

/// S-43: Time & Velocity screen showing ST-11 (Learning Velocity) and ST-12 (New cards/day).
class VelocityScreen extends ConsumerWidget {
  const VelocityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(statsRepositoryProvider);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.learningVelocity),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ST-12: New cards/day (30 d)
            QeSectionHeader(title: context.l10n.newCardsPerDay30Days),
            const SizedBox(height: 8),
            QePanel(
              child: FutureBuilder<List<DailyStatSummary>>(
                future: repo.getNewPerDay(30),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return _NewCardsChart(data: snapshot.data!);
                },
              ),
            ),
            const SizedBox(height: 24),

            // ST-11: Learning velocity (mastered per ISO week)
            QeSectionHeader(title: context.l10n.masteredPerWeek),
            const SizedBox(height: 8),
            QePanel(
              child: FutureBuilder<List<WeeklyVelocity>>(
                future: repo.getLearningVelocity(12), // 12 weeks
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return _VelocityChart(data: snapshot.data!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewCardsChart extends StatelessWidget {
  final List<DailyStatSummary> data;

  const _NewCardsChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.secondary;
    final gridColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.15,
    );

    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(child: Text(context.l10n.noData)),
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
                  color: primaryColor,
                  width: 6,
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
                  // Show every 7th label for 30 days
                  if (i % 7 != 0 && i != data.length - 1) {
                    return const SizedBox.shrink();
                  }
                  final key = data[i].dateKey;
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
                  context.l10n.newCardsCount(rod.toY.toInt()),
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
    if (maxVal <= 0) return 5;
    if (maxVal <= 10) return 10;
    if (maxVal <= 20) return 20;
    if (maxVal <= 50) return 50;
    return (maxVal / 10).ceil() * 10.0;
  }
}

class _VelocityChart extends StatelessWidget {
  final List<WeeklyVelocity> data;

  const _VelocityChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = context.qeColors.qeSuccess;
    final gridColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.15,
    );

    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(child: Text(context.l10n.noData)),
      );
    }

    final maxY = data.fold<int>(0, (max, d) => d.count > max ? d.count : max);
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
                  toY: d.count.toDouble(),
                  color: primaryColor,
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
                  // Show label for each week
                  final key = data[i].weekKey; // e.g. "2026-W05"
                  final parts = key.split('-W');
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      context.l10n.weekShortLabel(parts[1]),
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
                  context.l10n.masteredCount(rod.toY.toInt()),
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
    if (maxVal <= 0) return 5;
    if (maxVal <= 10) return 10;
    if (maxVal <= 20) return 20;
    if (maxVal <= 50) return 50;
    return (maxVal / 10).ceil() * 10.0;
  }
}
