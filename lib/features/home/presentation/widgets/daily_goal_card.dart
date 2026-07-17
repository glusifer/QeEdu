import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class DailyGoalCard extends StatelessWidget {
  final int reviewsDone;
  final int dailyGoal;
  final int xpEarned;
  final int queueSize;

  const DailyGoalCard({
    super.key,
    required this.reviewsDone,
    required this.dailyGoal,
    required this.xpEarned,
    required this.queueSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double progress = dailyGoal > 0 ? reviewsDone / dailyGoal : 0.0;
    final bool goalMet = reviewsDone >= dailyGoal;
    
    String ctaText;
    if (queueSize > 0) {
      ctaText = reviewsDone > 0 ? 'Continue session' : 'Start daily session';
    } else if (goalMet) {
      ctaText = 'Goal complete — practice more?';
    } else {
      ctaText = 'All caught up';
    }

    return QePanel(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: QeProgressRing(
                  value: progress.clamp(0.0, 1.0),
                  color: goalMet ? theme.colorScheme.primary : theme.colorScheme.secondary,
                  strokeWidth: 8,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Goal',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$reviewsDone / $dailyGoal reviews',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+$xpEarned XP today',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: (queueSize > 0 || goalMet) ? () {
                context.push('/session');
              } : null,
              child: Text(ctaText),
            ),
          ),
        ],
      ),
    );
  }
}
