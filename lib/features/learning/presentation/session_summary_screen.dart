import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/presentation/achievement_sheet.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

/// S-31. Displays the STORED session outcome — XP was computed and persisted
/// by the session provider (single write path, audit C2); this screen never
/// recomputes bonuses or multipliers.
class SessionSummaryScreen extends ConsumerStatefulWidget {
  final int totalQuestions;
  final int correctAnswers;
  final int finalXp;
  final int currentStreak;
  final int previousXp;

  const SessionSummaryScreen({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.finalXp,
    required this.currentStreak,
    required this.previousXp,
  });

  @override
  ConsumerState<SessionSummaryScreen> createState() =>
      _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<SessionSummaryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_checkCelebrations);
  }

  Future<void> _checkCelebrations() async {
    final achEngine = ref.read(achievementEngineProvider);
    final unseen = await achEngine.popUnseenCelebrations();
    if (!mounted) return;

    for (final def in unseen) {
      await AchievementSheet.show(context, def);
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final previousLevel = XpEngine.calculateLevel(widget.previousXp);
    final newLevel = XpEngine.calculateLevel(
      widget.previousXp + widget.finalXp,
    );
    final leveledUp = newLevel > previousLevel;

    final accuracy = widget.totalQuestions > 0
        ? widget.correctAnswers / widget.totalQuestions
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.sessionComplete),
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
                    Text(
                      '${(accuracy * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontFamily: QeFonts.mono,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      '${widget.correctAnswers} / ${widget.totalQuestions} correct',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // XP Card
              QeHeroCard(
                glow: leveledUp,
                child: Column(
                  children: [
                    Text('XP Earned', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      '+${widget.finalXp}',
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontFamily: QeFonts.mono,
                        color: context.qeColors.qeXp,
                      ),
                    ),
                    if (widget.currentStreak >= 7)
                      Text(
                        'Streak Multiplier x${widget.currentStreak >= 30 ? 1.2 : 1.1}',
                        style: theme.textTheme.bodySmall,
                      ),
                    if (leveledUp)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'Level Up! You are now Level $newLevel',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: context.qeColors.qeSuccess,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  context.go('/home');
                },
                child: Text(context.l10n.backToHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
