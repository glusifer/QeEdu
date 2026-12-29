import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/presentation/achievement_sheet.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

/// S-31. Displays the STORED session outcome and full question review
class SessionSummaryScreen extends ConsumerStatefulWidget {
  final int totalQuestions;
  final int correctAnswers;
  final int finalXp;
  final int currentStreak;

  /// Total XP before this session. Null for a past session opened from the
  /// history: whether it brought a new level isn't known.
  final int? previousXp;
  final List<QuestionReviewItem> userResponses;
  final bool isSingleRun;

  const SessionSummaryScreen({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.finalXp,
    required this.currentStreak,
    this.previousXp,
    this.userResponses = const [],
    this.isSingleRun = false,
  });

  @override
  ConsumerState<SessionSummaryScreen> createState() =>
      _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<SessionSummaryScreen> {
  String _filter = 'all'; // 'all', 'incorrect', 'correct'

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

    final previousXp = widget.previousXp;
    final newLevel = XpEngine.calculateLevel(
      (previousXp ?? 0) + widget.finalXp,
    );
    final leveledUp =
        previousXp != null && newLevel > XpEngine.calculateLevel(previousXp);

    final accuracy = widget.totalQuestions > 0
        ? widget.correctAnswers / widget.totalQuestions
        : 0.0;

    final incorrectAnswers = (widget.totalQuestions - widget.correctAnswers)
        .clamp(0, widget.totalQuestions);

    final filteredResponses = widget.userResponses.where((item) {
      if (_filter == 'incorrect') return !item.isCorrect;
      if (_filter == 'correct') return item.isCorrect;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.sessionComplete),
        automaticallyImplyLeading: previousXp == null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isSingleRun) ...[
                // Single Run Detailed Stats Panel
                QePanel(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              context.l10n.accuracy,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(accuracy * 100).toStringAsFixed(0)}%',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontFamily: QeFonts.mono,
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              context.l10n.correct,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.correctAnswers}',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontFamily: QeFonts.mono,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              context.l10n.wrong,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$incorrectAnswers',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontFamily: QeFonts.mono,
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Original Standard SRS Accuracy Card
                QePanel(
                  child: Column(
                    children: [
                      Text(
                        context.l10n.accuracy,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(accuracy * 100).toStringAsFixed(0)}%',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontFamily: QeFonts.mono,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        context.l10n.correctOutOfTotal(
                          widget.correctAnswers,
                          widget.totalQuestions,
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // XP Card
              QeHeroCard(
                glow: leveledUp,
                child: Column(
                  children: [
                    Text(
                      context.l10n.xpEarned,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: widget.isSingleRun ? 4 : 8),
                    Text(
                      '+${widget.finalXp}',
                      style: widget.isSingleRun
                          ? theme.textTheme.headlineMedium?.copyWith(
                              fontFamily: QeFonts.mono,
                              color: context.qeColors.qeXp,
                              fontWeight: FontWeight.bold,
                            )
                          : theme.textTheme.displayMedium?.copyWith(
                              fontFamily: QeFonts.mono,
                              color: context.qeColors.qeXp,
                            ),
                    ),
                    if (widget.currentStreak >= 7)
                      Text(
                        context.l10n.streakMultiplier(
                          '${widget.currentStreak >= 30 ? 1.2 : 1.1}',
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    if (leveledUp)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          context.l10n.levelUpNowLevel(newLevel),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: context.qeColors.qeSuccess,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Question Review Section (Only shown when Single-Run is ON)
              if (widget.isSingleRun && widget.userResponses.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text(
                  context.l10n.reviewQuestionsAndAnswers,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(
                          context.l10n.filterAllCount(
                            widget.userResponses.length,
                          ),
                        ),
                        selected: _filter == 'all',
                        onSelected: (_) => setState(() => _filter = 'all'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(
                          context.l10n.filterIncorrectCount(
                            widget.userResponses
                                .where((i) => !i.isCorrect)
                                .length,
                          ),
                        ),
                        selected: _filter == 'incorrect',
                        onSelected: (_) =>
                            setState(() => _filter = 'incorrect'),
                        selectedColor: Colors.red.withValues(alpha: 0.2),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(
                          context.l10n.filterCorrectCount(
                            widget.userResponses
                                .where((i) => i.isCorrect)
                                .length,
                          ),
                        ),
                        selected: _filter == 'correct',
                        onSelected: (_) => setState(() => _filter = 'correct'),
                        selectedColor: Colors.green.withValues(alpha: 0.2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Question Cards List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredResponses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final item = filteredResponses[index];
                    return _QuestionReviewCard(item: item);
                  },
                ),
              ],

              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  ref.invalidate(chapterDetailStatsProvider);
                  ref.invalidate(chapterStatsProvider);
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

class _QuestionReviewCard extends StatelessWidget {
  final QuestionReviewItem item;

  const _QuestionReviewCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    List<String> options = [];
    List<int> correctIndices = [];
    try {
      options = (jsonDecode(item.question.optionsJson) as List).cast<String>();
      correctIndices = (jsonDecode(item.question.correctJson) as List)
          .cast<int>();
    } catch (_) {}

    return QePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                item.isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: item.isCorrect ? Colors.green : Colors.red,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.question.stem,
                  textDirection: contentDirection(item.question.stem),
                  textAlign: contentAlign(context),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Options List
          ...List.generate(options.length, (i) {
            final isUserSelected = item.selectedIndices.contains(i);
            final isCorrectOption = correctIndices.contains(i);

            Color bgColor = Colors.transparent;
            Color borderColor = theme.colorScheme.outlineVariant;
            Widget? trailingWidget;

            if (isUserSelected && item.isCorrect) {
              bgColor = Colors.green.withValues(alpha: 0.12);
              borderColor = Colors.green;
              trailingWidget = Text(
                '✅ ${context.l10n.yourAnswer}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            } else if (isUserSelected && !item.isCorrect) {
              bgColor = Colors.red.withValues(alpha: 0.12);
              borderColor = Colors.red;
              trailingWidget = Text(
                '❌ ${context.l10n.yourAnswer}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            } else if (isCorrectOption) {
              bgColor = Colors.green.withValues(alpha: 0.08);
              borderColor = Colors.green.shade300;
              trailingWidget = Text(
                '✅ ${context.l10n.correctAnswer}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              // The label goes under an answer that leaves it no room.
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      options[i],
                      textDirection: contentDirection(options[i]),
                      textAlign: contentAlign(context),
                      style: theme.textTheme.bodyMedium,
                    ),
                    ?trailingWidget,
                  ],
                ),
              ),
            );
          }),

          // Explanation
          if (item.question.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_outline,
                        size: 18,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        context.l10n.explanation,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.question.explanation,
                    textDirection: contentDirection(item.question.explanation),
                    textAlign: contentAlign(context),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
