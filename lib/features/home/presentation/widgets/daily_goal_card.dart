import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/home/presentation/widgets/study_packs.dart';

class DailyGoalCard extends StatelessWidget {
  final int reviewsDone;
  final int dailyGoal;
  final int xpEarned;
  final int queueSize;

  /// No session can start then, so the button leads to the switches.
  final bool allPaused;

  const DailyGoalCard({
    super.key,
    required this.reviewsDone,
    required this.dailyGoal,
    required this.xpEarned,
    required this.queueSize,
    this.allPaused = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double progress = dailyGoal > 0 ? reviewsDone / dailyGoal : 0.0;
    final bool goalMet = reviewsDone >= dailyGoal;

    String ctaText;
    if (allPaused) {
      ctaText = context.l10n.choosePacks;
    } else if (queueSize > 0) {
      ctaText = reviewsDone > 0
          ? context.l10n.continueSession
          : context.l10n.startDailySession;
    } else if (goalMet) {
      ctaText = context.l10n.goalCompletePracticeMore;
    } else {
      ctaText = context.l10n.allCaughtUpShort;
    }

    return QeHeroCard(
      glow: goalMet || queueSize > 0,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: QeProgressRing(
                  progress: progress.clamp(0.0, 1.0),
                  valueText: '$reviewsDone/$dailyGoal',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.dailyGoal,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.reviewsProgress(reviewsDone, dailyGoal),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.xpEarnedToday(xpEarned),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: QeFonts.mono,
                        color: context.qeColors.qeXp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (allPaused) ...[
            Text(
              context.l10n.allPacksPaused,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (allPaused) {
                  StudyPacksSheet.show(context);
                } else if (queueSize > 0) {
                  context.push('/session');
                } else {
                  context.push(
                    '/session',
                    extra: {'mode': 'custom', 'limit': 20, 'includeNew': true},
                  );
                }
              },
              child: Text(ctaText),
            ),
          ),
        ],
      ),
    );
  }
}
