import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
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
        title: context.l10n.myProfile,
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
              title: context.l10n.couldNotLoadYourProfile,
              hint: context.l10n.yourDataIsSafeTryAgain,
              buttonLabel: context.l10n.retry,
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
                      Text(
                        context.l10n.levelN(level),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontSize:
                                  (Theme.of(
                                        context,
                                      ).textTheme.headlineSmall?.fontSize ??
                                      24) *
                                  1.2,
                            ),
                      ),
                      const SizedBox(height: QeSpace.xs),
                      Text(
                        context.l10n.lifetimeXpValue(stats.lifetimeXp),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontSize:
                                  (Theme.of(
                                        context,
                                      ).textTheme.titleMedium?.fontSize ??
                                      16) *
                                  1.2,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: QeSpace.lg),
                QeSectionHeader(title: context.l10n.lifetimeStats),
                Row(
                  children: [
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.lifetimeReviews}',
                        caption: context.l10n.reviews,
                        icon: Icons.repeat,
                      ),
                    ),
                    const SizedBox(width: QeSpace.md),
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.streakBest}',
                        caption: context.l10n.bestStreak,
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
                        caption: context.l10n.mastered,
                        icon: Icons.verified,
                        iconColor: context.qeColors.qeMastered,
                      ),
                    ),
                    const SizedBox(width: QeSpace.md),
                    Expanded(
                      child: QeStatTile(
                        value: '${stats.weakCount}',
                        caption: context.l10n.weak,
                        icon: Icons.warning_amber,
                        iconColor: context.qeColors.qeWarning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: QeSpace.lg),
                QeSectionHeader(title: context.l10n.activePacks),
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
                              subtitle: Text(
                                context.l10n.questionsCount(p.questionCount),
                              ),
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
