import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsDashboardProvider);
    // One level formula app-wide (spec §13.11.4), same as the session summary.
    final level = XpEngine.calculateLevel(stats.lifetimeXp);
    final db = ref.watch(dbProvider);

    return Scaffold(
      appBar: QeAppBar(
        title: 'My Profile',
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/profile/settings'),
          ),
        ],
      ),
      body: stats.error != null
          ? QeErrorState(
              icon: Icons.error_outline,
              title: "Couldn't load your profile",
              hint: 'Your data is safe. Try again.',
              buttonLabel: 'Retry',
              onButtonPressed: () =>
                  ref.read(statsDashboardProvider.notifier).retry(),
            )
          : stats.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(QeSpace.md),
              children: [
                QeHeroCard(
                  glow: true,
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: QeSpace.md),
                      Text(
                        'Level $level',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        '${stats.lifetimeXp} Lifetime XP',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: QeSpace.lg),
                const QeSectionHeader(title: 'Lifetime Stats'),
                Row(
                  children: [
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.lifetimeReviews}',
                        caption: 'Reviews',
                        icon: Icons.repeat,
                      ),
                    ),
                    const SizedBox(width: QeSpace.md),
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.streakBest}',
                        caption: 'Best Streak',
                        icon: Icons.local_fire_department,
                        iconColor: context.qeColors.qeStreak,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: QeSpace.md),
                Row(
                  children: [
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.masteredCount}',
                        caption: 'Mastered',
                        icon: Icons.verified,
                        iconColor: context.qeColors.qeMastered,
                      ),
                    ),
                    const SizedBox(width: QeSpace.md),
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.weakCount}',
                        caption: 'Weak',
                        icon: Icons.warning_amber,
                        iconColor: context.qeColors.qeWarning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: QeSpace.lg),
                const QeSectionHeader(title: 'Active Packs'),
                FutureBuilder(
                  future: db.select(db.packs).get(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }
                    final packs = snapshot.data as List<Pack>;
                    final activePacks = packs
                        .where((p) => !p.isArchived)
                        .toList();
                    if (activePacks.isEmpty) {
                      return Text(context.l10n.noActivePacks);
                    }
                    return Column(
                      children: activePacks
                          .map(
                            (p) => ListTile(
                              leading: const Icon(Icons.library_books),
                              title: Text(p.title),
                              subtitle: Text('${p.questionCount} questions'),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
