import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/certifications/data/certifications_repository.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';
import 'package:qe_edu/features/home/presentation/widgets/continue_list.dart';
import 'package:qe_edu/features/home/presentation/widgets/daily_goal_card.dart';
import 'package:qe_edu/features/home/presentation/widgets/due_tiles.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final nearestExam = ref.watch(nearestExamProvider).valueOrNull;
    final theme = Theme.of(context);

    // Greeting based on time
    final hour = ref.watch(clockProvider).now().hour;
    String greeting = context.l10n.goodMorning;
    if (hour >= 12 && hour < 17) {
      greeting = context.l10n.goodAfternoon;
    } else if (hour >= 17) {
      greeting = context.l10n.goodEvening;
    }

    if (homeState.error != null) {
      return Scaffold(
        appBar: QeAppBar(title: context.l10n.home),
        body: QeErrorState(
          icon: Icons.error_outline,
          title: context.l10n.couldNotLoadYourProgress,
          hint: context.l10n.yourDataIsSafeTryAgain,
          buttonLabel: context.l10n.retry,
          onButtonPressed: () => ref.read(homeStateProvider.notifier).retry(),
        ),
      );
    }

    if (homeState.isLoading) {
      return Scaffold(
        appBar: QeAppBar(title: context.l10n.home),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: QeAppBar(
        title: greeting,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: QeStreakBadge(days: homeState.streakCurrent),
          ),
        ],
      ),
      body: SafeArea(
        child: !homeState.hasAnyPacks
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    QeEmptyState(
                      icon: Icons.library_books,
                      title: context.l10n.noPacksYet,
                      hint: context.l10n.importYourFirstPackHint,
                      buttonLabel: context.l10n.importPack,
                      onButtonPressed: () =>
                          context.push('/${QeRoutes.import}'),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        // Navigate to import and pass the sample pack flag
                        context.push(
                          '/${QeRoutes.import}',
                          extra: {'sample': true},
                        );
                      },
                      child: Text(context.l10n.tryTheSamplePack),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (nearestExam != null &&
                        nearestExam.examDate != null) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: QeBadgeChip(
                          label: nearestExam.name,
                          count: () {
                            final days = DateTime.fromMillisecondsSinceEpoch(
                              nearestExam.examDate!,
                            ).difference(ref.read(clockProvider).now()).inDays;
                            return days <= 0
                                ? context.l10n.examCountdownToday
                                : context.l10n.examCountdownDays(days);
                          }(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (homeState.freezeConsumed) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: QeBorderRadius.lg,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.ac_unit,
                              color: theme.colorScheme.primary,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.streakSaved,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    context.l10n.streakFreezeUsedYesterday,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    DailyGoalCard(
                      reviewsDone: homeState.reviewsDoneToday,
                      dailyGoal: homeState.dailyGoal,
                      xpEarned: homeState.xpEarnedToday,
                      queueSize:
                          homeState.dueNowCount + homeState.newAvailableCount,
                    ),
                    const SizedBox(height: 16),
                    if (homeState.activeSessionId != null) ...[
                      QePanel(
                        color: theme.colorScheme.primaryContainer,
                        child: Row(
                          children: [
                            Icon(
                              Icons.play_circle_fill,
                              color: theme.colorScheme.primary,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.activeSession,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    context.l10n.youHaveASessionInProgress,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                context.push(
                                  '/${QeRoutes.session}',
                                  extra: {
                                    'mode': homeState.activeSessionMode,
                                    'resumeSessionId':
                                        homeState.activeSessionId,
                                  },
                                );
                              },
                              child: Text(context.l10n.continueAction),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    DueTiles(
                      dueNow: homeState.dueNowCount,
                      newAvailable: homeState.newAvailableCount,
                      weakCount: homeState.weakCount,
                      onWeakTapped: () {
                        if (homeState.weakCount > 0) {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => SessionSetupSheet(
                              mode: 'weak',
                              maxAvailable: homeState.weakCount,
                            ),
                          );
                        }
                      },
                    ),
                    if (homeState.weakCount > 0) ...[
                      const SizedBox(height: 16),
                      QePanel(
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: context.qeColors.qeWarning,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                context.l10n.weakQuestionsNeedAttention(
                                  homeState.weakCount,
                                ),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) => SessionSetupSheet(
                                    mode: 'weak',
                                    maxAvailable: homeState.weakCount,
                                  ),
                                );
                              },
                              child: Text(context.l10n.practiceWeak),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const ContinueList(),
                    // Achievement teaser
                    const SizedBox(height: 24),
                    QeSectionHeader(
                      title: context.l10n.achievements,
                      actionLabel: context.l10n.viewAll,
                      onAction: () => context.push('/achievements'),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => context.push('/achievements'),
                      borderRadius: QeBorderRadius.lg,
                      child: QePanel(
                        child: Row(
                          children: [
                            Icon(
                              Icons.emoji_events,
                              color: context.qeColors.qeXp,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.trophyRoom,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    context.l10n.seeYourLearningMilestones,
                                    style: theme.textTheme.bodySmall,
                                  ),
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
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }
}
