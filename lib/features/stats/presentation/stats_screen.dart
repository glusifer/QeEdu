import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/features/stats/presentation/widgets/activity_chart.dart';
import 'package:qe_edu/features/stats/presentation/widgets/forecast_chart.dart';

/// S-40: Stats dashboard screen with metric tiles + charts.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(achievementEngineProvider).evaluateUiInteraction('stats');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(statsDashboardProvider);
    if (state.error != null) {
      return Scaffold(
        appBar: QeAppBar(title: context.l10n.statistics),
        body: QeErrorState(
          icon: Icons.error_outline,
          title: context.l10n.couldNotLoadStatistics,
          hint: context.l10n.yourDataIsSafeTryAgain,
          buttonLabel: context.l10n.retry,
          onButtonPressed: () =>
              ref.read(statsDashboardProvider.notifier).retry(),
        ),
      );
    }

    if (state.isLoading) {
      return Scaffold(
        appBar: QeAppBar(title: context.l10n.statistics),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.statistics),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Metric tiles row 1 ──
            Row(
              children: [
                Expanded(
                  child: QeMetricTile(
                    value: state.reviewsToday.toString(),
                    label: context.l10n.reviewsToday,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeMetricTile(
                    value: _formatAccuracy(state.accuracy7d),
                    label: context.l10n.accuracy7d,
                    accent: context.qeColors.qeSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Metric tiles row 2 ──
            Row(
              children: [
                Expanded(
                  child: QeMetricTile(
                    value: '${state.streakCurrent}',
                    label: context.l10n.currentStreak,
                    accent: context.qeColors.qeStreak,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeMetricTile(
                    value: '${state.streakBest}',
                    label: context.l10n.bestStreak,
                    accent: context.qeColors.qeStreak,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Metric tiles row 3 ──
            Row(
              children: [
                Expanded(
                  child: QeMetricTile(
                    value: '${state.masteredCount}',
                    label: context.l10n.mastered,
                    accent: context.qeColors.qeMastered,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeMetricTile(
                    value: '${state.weakCount}',
                    label: context.l10n.weak,
                    accent: context.qeColors.qeWarning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Metric tiles row 4 ──
            Row(
              children: [
                Expanded(
                  child: QeMetricTile(
                    value: _formatTime(context, state.timeStudied7dMs),
                    label: context.l10n.studyTime7d,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeMetricTile(
                    value: '${state.lifetimeXp}',
                    label: context.l10n.lifetimeXp,
                    accent: context.qeColors.qeXp,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── ST-8 Activity chart ──
            QeSectionHeader(title: context.l10n.activity14Days),
            const SizedBox(height: 8),
            QePanel(child: ActivityChart(data: state.activityData)),
            const SizedBox(height: 24),

            // ── ST-9 Forecast chart ──
            QeSectionHeader(title: context.l10n.dueForecast14Days),
            const SizedBox(height: 8),
            QePanel(child: ForecastChart(data: state.forecastData)),
            const SizedBox(height: 24),

            // ── Deep Dives ──
            QeSectionHeader(title: context.l10n.deepDives),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: context.l10n.retention,
              subtitle: context.l10n.matureVsYoungRetentionRates,
              icon: Icons.memory,
              onTap: () => context.go('/stats/retention'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: context.l10n.topics,
              subtitle: context.l10n.accuracyBreakdownByTopic,
              icon: Icons.subject,
              onTap: () => context.go('/stats/topics'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: context.l10n.learningVelocity,
              subtitle: context.l10n.newCardsAndMasteryRate,
              icon: Icons.speed,
              onTap: () => context.go('/stats/velocity'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: context.l10n.heatmap,
              subtitle: context.l10n.activityOverTheLast26Weeks,
              icon: Icons.calendar_month,
              onTap: () => context.go('/stats/heatmap'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: context.l10n.sessions,
              subtitle: context.l10n.historyOfCompletedSessions,
              icon: Icons.history,
              onTap: () => context.go('/stats/sessions'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _formatAccuracy(double? accuracy) {
    if (accuracy == null) return '—';
    return '${(accuracy * 100).toStringAsFixed(0)}%';
  }

  String _formatTime(BuildContext context, int ms) {
    final minutes = ms ~/ 60000;
    if (minutes < 60) return context.l10n.durationMinutesShort(minutes);
    final hours = minutes ~/ 60;
    final remaining = minutes % 60;
    return context.l10n.durationHoursMinutesShort(hours, remaining);
  }
}

class _DeepDiveTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _DeepDiveTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: QeBorderRadius.lg,
      child: QePanel(
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
