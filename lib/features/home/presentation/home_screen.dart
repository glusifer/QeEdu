import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';
import 'package:qe_edu/features/home/presentation/widgets/continue_list.dart';
import 'package:qe_edu/features/home/presentation/widgets/daily_goal_card.dart';
import 'package:qe_edu/features/home/presentation/widgets/due_tiles.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final theme = Theme.of(context);

    // Greeting based on time
    final hour = ref.watch(clockProvider).now().hour;
    String greeting = 'Good morning';
    if (hour >= 12 && hour < 17) {
      greeting = 'Good afternoon';
    } else if (hour >= 17) {
      greeting = 'Good evening';
    }

    if (homeState.isLoading) {
      return const Scaffold(
        appBar: QeAppBar(title: 'Home'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: QeAppBar(
        title: greeting,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Chip(
              avatar: Icon(
                homeState.hasArmedFreeze
                    ? Icons.ac_unit
                    : Icons.local_fire_department,
                color: homeState.streakCurrent > 0 || homeState.hasArmedFreeze
                    ? Colors.orange
                    : Colors.grey,
                size: 18,
              ),
              label: Text(
                '${homeState.streakCurrent}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: false
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    QeEmptyState(
                      icon: Icons.library_books,
                      title: 'No Packs Yet',
                      hint:
                          'Import your first flashcard pack to start learning.',
                      buttonLabel: 'Import Pack',
                      onButtonPressed: () => context.go('/${QeRoutes.import}'),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        // Navigate to import and pass the sample pack flag
                        context.go(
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
                    if (homeState.freezeConsumed) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.ac_unit,
                              color: Colors.blue,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Streak Saved!',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    'A streak freeze was used yesterday.',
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
                            const Icon(
                              Icons.play_circle_fill,
                              color: Colors.blue,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Active Session',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'You have a session in progress.',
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
                              child: const Text('Continue'),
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
                            builder: (context) =>
                                const SessionSetupSheet(mode: 'weak'),
                          );
                        }
                      },
                    ),
                    if (homeState.weakCount > 0) ...[
                      const SizedBox(height: 16),
                      QePanel(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                '${homeState.weakCount} weak questions need attention',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) =>
                                      const SessionSetupSheet(mode: 'weak'),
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
                      title: 'Achievements',
                      actionLabel: 'View all',
                      onAction: () => context.go('/achievements'),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => context.go('/achievements'),
                      borderRadius: BorderRadius.circular(12),
                      child: QePanel(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              color: Colors.amber,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Trophy Room',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'See your learning milestones',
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
