import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

class SessionSummaryScreen extends StatelessWidget {
  final int totalQuestions;
  final int correctAnswers;
  final int baseSessionXp;
  final bool queueExhausted;
  final bool dailyGoalCrossed;
  final int currentStreak;
  final int previousXp;

  const SessionSummaryScreen({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.baseSessionXp,
    required this.queueExhausted,
    required this.dailyGoalCrossed,
    required this.currentStreak,
    required this.previousXp,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final finalXp = XpEngine.calculateSessionXp(
      baseAnswerXpTotal: baseSessionXp,
      isQueueExhausted: queueExhausted,
      isDailyGoalCrossedInSession: dailyGoalCrossed,
      currentStreak: currentStreak,
    );

    final previousLevel = XpEngine.calculateLevel(previousXp);
    final newLevel = XpEngine.calculateLevel(previousXp + finalXp);
    final leveledUp = newLevel > previousLevel;

    double accuracy = totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Complete'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Accuracy Card
              QePanel(
                child: Column(
                  children: [
                    Text('Accuracy', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('${(accuracy * 100).toStringAsFixed(0)}%', style: theme.textTheme.displayMedium?.copyWith(color: theme.colorScheme.primary)),
                    Text('$correctAnswers / $totalQuestions correct', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // XP Card
              QePanel(
                child: Column(
                  children: [
                    Text('XP Earned', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('+$finalXp', style: theme.textTheme.displayMedium?.copyWith(color: Colors.orange)),
                    if (currentStreak >= 7)
                      Text('Streak Multiplier x${currentStreak >= 30 ? 1.2 : 1.1}', style: theme.textTheme.bodySmall),
                    if (leveledUp)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('Level Up! You are now Level $newLevel', style: theme.textTheme.titleSmall?.copyWith(color: Colors.green)),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  context.go('/');
                },
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
