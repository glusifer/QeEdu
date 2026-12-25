import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/features/stats/presentation/widgets/stats_bar_chart.dart';

final _newPerDayProvider = FutureProvider.autoDispose<List<DailyStatSummary>>(
  (ref) => ref.watch(statsRepositoryProvider).getNewPerDay(30),
);

final _velocityProvider = FutureProvider.autoDispose<List<WeeklyVelocity>>(
  (ref) => ref.watch(statsRepositoryProvider).getLearningVelocity(12),
);

/// S-43: Time & Velocity screen showing ST-11 (Learning Velocity) and ST-12 (New cards/day).
class VelocityScreen extends ConsumerWidget {
  const VelocityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: QeAppBar(title: l10n.learningVelocity),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ST-12: New cards/day (30 d)
            QeSectionHeader(title: l10n.newCardsPerDay30Days),
            const SizedBox(height: 8),
            QePanel(
              child: QeAsyncView(
                value: ref.watch(_newPerDayProvider),
                onRetry: () => ref.invalidate(_newPerDayProvider),
                builder: (days) {
                  String date(int i) =>
                      context.shortDate(DateTime.parse(days[i].dateKey));
                  return StatsBarChart(
                    values: [for (final d in days) d.reviewsDone],
                    color: (_) => Theme.of(context).colorScheme.secondary,
                    barWidth: 6,
                    label: (i) =>
                        showBarLabel(i, days.length, every: 7) ? date(i) : null,
                    tooltip: (i) =>
                        '${l10n.newCardsCount(days[i].reviewsDone)}\n${date(i)}',
                    emptyText: l10n.noData,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // ST-11: Learning velocity (mastered per ISO week)
            QeSectionHeader(title: l10n.masteredPerWeek),
            const SizedBox(height: 8),
            QePanel(
              child: QeAsyncView(
                value: ref.watch(_velocityProvider),
                onRetry: () => ref.invalidate(_velocityProvider),
                builder: (weeks) => StatsBarChart(
                  values: [for (final w in weeks) w.count],
                  color: (_) => context.qeColors.qeSuccess,
                  // The day the week starts: few people know week numbers.
                  label: (i) => showBarLabel(i, weeks.length)
                      ? context.shortDate(weeks[i].monday)
                      : null,
                  tooltip: (i) =>
                      '${l10n.masteredCount(weeks[i].count)}\n'
                      '${context.shortDate(weeks[i].monday)}',
                  emptyText: l10n.noData,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
