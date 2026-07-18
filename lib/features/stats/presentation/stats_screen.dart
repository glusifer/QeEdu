import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:qe_edu/features/stats/presentation/widgets/activity_chart.dart';
import 'package:qe_edu/features/stats/presentation/widgets/forecast_chart.dart';

/// S-40: Stats dashboard screen with metric tiles + charts.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statsDashboardProvider);
    final theme = Theme.of(context);

    if (state.isLoading) {
      return const Scaffold(
        appBar: QeAppBar(title: 'Statistics'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: const QeAppBar(title: 'Statistics'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Metric tiles row 1 ──
            Row(
              children: [
                Expanded(
                  child: QeStatTile(
                    value: state.reviewsToday.toString(),
                    caption: 'Reviews today',
                    icon: Icons.check_circle_outline,
                    iconColor: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeStatTile(
                    value: _formatAccuracy(state.accuracy7d),
                    caption: 'Accuracy (7d)',
                    icon: Icons.track_changes,
                    iconColor: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Metric tiles row 2 ──
            Row(
              children: [
                Expanded(
                  child: QeStatTile(
                    value: '${state.streakCurrent}',
                    caption: 'Current streak',
                    icon: Icons.local_fire_department,
                    iconColor: Colors.deepOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeStatTile(
                    value: '${state.streakBest}',
                    caption: 'Best streak',
                    icon: Icons.emoji_events,
                    iconColor: Colors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Metric tiles row 3 ──
            Row(
              children: [
                Expanded(
                  child: QeStatTile(
                    value: '${state.masteredCount}',
                    caption: 'Mastered',
                    icon: Icons.workspace_premium,
                    iconColor: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeStatTile(
                    value: '${state.weakCount}',
                    caption: 'Weak',
                    icon: Icons.warning_amber,
                    iconColor: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Metric tiles row 4 ──
            Row(
              children: [
                Expanded(
                  child: QeStatTile(
                    value: _formatTime(state.timeStudied7dMs),
                    caption: 'Study time (7d)',
                    icon: Icons.timer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QeStatTile(
                    value: '${state.lifetimeXp}',
                    caption: 'Lifetime XP',
                    icon: Icons.star,
                    iconColor: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── ST-8 Activity chart ──
            QeSectionHeader(title: 'Activity (14 days)'),
            const SizedBox(height: 8),
            QePanel(
              child: ActivityChart(data: state.activityData),
            ),
            const SizedBox(height: 24),

            // ── ST-9 Forecast chart ──
            QeSectionHeader(title: 'Due forecast (14 days)'),
            const SizedBox(height: 8),
            QePanel(
              child: ForecastChart(data: state.forecastData),
            ),
            const SizedBox(height: 24),

            // ── Deep Dives ──
            QeSectionHeader(title: 'Deep Dives'),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: 'Retention',
              subtitle: 'Mature vs young retention rates',
              icon: Icons.memory,
              onTap: () => context.go('/stats/retention'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: 'Topics',
              subtitle: 'Accuracy breakdown by topic',
              icon: Icons.subject,
              onTap: () => context.go('/stats/topics'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: 'Learning Velocity',
              subtitle: 'New cards and mastery rate',
              icon: Icons.speed,
              onTap: () => context.go('/stats/velocity'),
            ),
            const SizedBox(height: 8),
            _DeepDiveTile(
              title: 'Heatmap',
              subtitle: 'Activity over the last 26 weeks',
              icon: Icons.calendar_month,
              onTap: () => context.go('/stats/heatmap'),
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

  String _formatTime(int ms) {
    final minutes = ms ~/ 60000;
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final remaining = minutes % 60;
    return '${hours}h ${remaining}m';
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
      borderRadius: BorderRadius.circular(12),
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
            Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

