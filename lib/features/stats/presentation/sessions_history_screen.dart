import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/session_history_repository.dart';
import 'package:qe_edu/features/stats/domain/session_display_helpers.dart';
import 'package:qe_edu/features/stats/presentation/providers/session_history_provider.dart';

class SessionsHistoryScreen extends ConsumerWidget {
  const SessionsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionHistoryProvider);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.sessionsHistory),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
              child: QeEmptyState(
                icon: Icons.history_rounded,
                title: context.l10n.noSessionsYet,
                hint: context.l10n.completedStudySessionsWillAppearHere,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) =>
                _SessionCard(session: sessions[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text(context.l10n.errorWithDetails(err.toString()))),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final Session session;
  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.qeColors;

    final dt = DateTime.fromMillisecondsSinceEpoch(session.startedAt);
    final dateStr = context.dateAndTime(dt);

    final answered = session.answeredCount;
    final correct = session.correctCount;
    final accuracy = answered > 0 ? (correct / answered * 100) : 0.0;

    final accuracyColor = accuracy >= 70
        ? colors.qeSuccess
        : accuracy >= 50
        ? Colors.amber.shade700
        : theme.colorScheme.error;

    final duration = SessionHistoryRepository.durationMs(session);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: const RoundedRectangleBorder(borderRadius: QeBorderRadius.lg),
      child: InkWell(
        borderRadius: QeBorderRadius.lg,
        onTap: () =>
            context.push('/stats/sessions/${session.id}', extra: session),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row ─────────────────────────────────────────
              // The mode moves to its own line when both don't fit.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  spacing: 12,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            dateStr,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Mode chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        modeLabel(context.l10n, session.mode),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // ── Stat row ───────────────────────────────────────────
              // The XP, and then the numbers, go to a new line when the text
              // is large.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  spacing: 12,
                  children: [
                    Wrap(
                      runSpacing: 6,
                      spacing: 12,
                      children: [
                        // Score
                        _StatChip(
                          icon: Icons.check_circle_outline_rounded,
                          label: '$correct/$answered',
                          color: theme.colorScheme.onSurface,
                        ),
                        // Accuracy
                        _StatChip(
                          icon: Icons.percent_rounded,
                          label: accuracy.toStringAsFixed(1),
                          color: accuracyColor,
                          bold: true,
                        ),
                        // Duration
                        _StatChip(
                          icon: Icons.timer_outlined,
                          label: formatDuration(context.l10n, duration),
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    // XP badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.qeXp.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.l10n.xpGainedBadge(session.xpEarned),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.qeXp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool bold;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
