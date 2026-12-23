import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

/// S-44: Heatmap grid (P2 feature) showing 26 weeks of activity.
class HeatmapScreen extends ConsumerWidget {
  const HeatmapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(statsRepositoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.activityHeatmap),
      body: FutureBuilder<List<HeatmapDay>>(
        future: repo.getHeatmapData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          if (data.isEmpty) {
            return Center(child: Text(context.l10n.noData));
          }

          // Data comes back oldest first (last 182 days).
          // We want to lay this out in a grid where columns are weeks, rows are weekdays.
          // Standard GitHub style: Sunday -> Saturday down columns.
          // Let's group into weeks.

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.last26Weeks,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true, // Scroll to newest (right) by default
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Weekday labels
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const _Label(''),
                          _Label(context.l10n.weekdayMonShort),
                          const _Label(''),
                          _Label(context.l10n.weekdayWedShort),
                          const _Label(''),
                          _Label(context.l10n.weekdayFriShort),
                          const _Label(''),
                        ],
                      ),
                      const SizedBox(width: 8),
                      // The Grid
                      _buildGrid(context, data),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Legend
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      context.l10n.heatmapLess,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 4),
                    const _LegendBox(0),
                    const _LegendBox(1),
                    const _LegendBox(2),
                    const _LegendBox(3),
                    const _LegendBox(4),
                    const SizedBox(width: 4),
                    Text(
                      context.l10n.heatmapMore,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<HeatmapDay> data) {
    // To make it a clean grid, we need to know the weekday of the first element
    // and pad the first week if necessary.
    final firstDay = data.first;
    // DateTime.weekday is 1 (Mon) - 7 (Sun). Let's use Mon=0, Sun=6.
    final int firstWeekdayIdx = firstDay.weekday - 1;

    // Pad the front with nulls
    final List<HeatmapDay?> paddedData = List.filled(
      firstWeekdayIdx,
      null,
      growable: true,
    );
    paddedData.addAll(data);

    final numWeeks = (paddedData.length / 7).ceil();
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final emptyColor = theme.colorScheme.surfaceContainerHighest;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(numWeeks, (weekIdx) {
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 4),
          child: Column(
            children: List.generate(7, (dayIdx) {
              final dataIdx = weekIdx * 7 + dayIdx;
              if (dataIdx >= paddedData.length) {
                return const _EmptyBox();
              }
              final dayData = paddedData[dataIdx];
              if (dayData == null) {
                return const _EmptyBox();
              }

              // Color based on intensity bucket 0-4
              // 0: emptyColor
              // 1: alpha 0.15
              // 2: alpha 0.35
              // 3: alpha 0.6
              // 4: alpha 1.0
              Color cellColor = emptyColor;
              if (dayData.intensityBucket == 1) {
                cellColor = primaryColor.withValues(alpha: 0.25);
              } else if (dayData.intensityBucket == 2) {
                cellColor = primaryColor.withValues(alpha: 0.50);
              } else if (dayData.intensityBucket == 3) {
                cellColor = primaryColor.withValues(alpha: 0.75);
              } else if (dayData.intensityBucket == 4) {
                cellColor = primaryColor;
              }

              return Tooltip(
                message: context.l10n.reviewsOnDate(
                  dayData.reviewsDone,
                  dayData.dateKey,
                ),
                child: Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.only(bottom: 4),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Center(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
        ),
      ),
    );
  }
}

class _LegendBox extends StatelessWidget {
  final int intensity;
  const _LegendBox(this.intensity);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final emptyColor = theme.colorScheme.surfaceContainerHighest;

    Color cellColor = emptyColor;
    if (intensity == 1) {
      cellColor = primaryColor.withValues(alpha: 0.25);
    } else if (intensity == 2) {
      cellColor = primaryColor.withValues(alpha: 0.50);
    } else if (intensity == 3) {
      cellColor = primaryColor.withValues(alpha: 0.75);
    } else if (intensity == 4) {
      cellColor = primaryColor;
    }

    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
