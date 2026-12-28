import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';
import 'package:qe_edu/features/gamification/presentation/achievement_text.dart';

final achievementsProvider = StreamProvider.autoDispose<List<Achievement>>(
  (ref) =>
      ref.watch(dbProvider).select(ref.watch(dbProvider).achievements).watch(),
);

/// S-51: Achievements gallery.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.achievements),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text(context.l10n.errorWithDetails('$err'))),
        data: (saved) {
          final Map<String, Achievement> savedMap = {
            for (var a in saved) a.code: a,
          };

          // Group catalog by 'group'
          final grouped = <String, List<AchievementDef>>{};
          for (final def in AchievementCatalog.all) {
            grouped.putIfAbsent(def.group, () => []).add(def);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: grouped.keys.length,
            itemBuilder: (context, index) {
              final groupName = grouped.keys.elementAt(index);
              final defs = grouped[groupName]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QeSectionHeader(
                    title: context.l10n.achievementGroup(groupName),
                  ),
                  const SizedBox(height: 8),
                  ...defs.map((def) {
                    final record = savedMap[def.code];
                    final isUnlocked = record?.unlockedAt != null;
                    final progress = record?.progress ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AchievementCard(
                        def: def,
                        isUnlocked: isUnlocked,
                        progress: progress,
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final AchievementDef def;
  final bool isUnlocked;
  final int progress;

  const _AchievementCard({
    required this.def,
    required this.isUnlocked,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // For surprises, hide details if locked.
    final bool hideDetails = def.isSurprise && !isUnlocked;

    final title = hideDetails ? '???' : context.l10n.achievementName(def);
    final desc = hideDetails
        ? context.l10n.keepPlayingToDiscoverAchievement
        : context.l10n.achievementDescription(def);

    final iconColor = isUnlocked
        ? context.qeColors.qeXp
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3);
    final bgColor = isUnlocked
        ? theme.colorScheme.surfaceContainerHighest
        : theme.colorScheme.surface;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: QeBorderRadius.lg,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.emoji_events, color: iconColor, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isUnlocked
                        ? null
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  desc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isUnlocked
                        ? null
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (!isUnlocked && !def.isSurprise && def.target > 1) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress / def.target,
                    backgroundColor: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.2),
                    minHeight: 4,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$progress / ${def.target}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isUnlocked)
            Icon(Icons.check_circle, color: theme.colorScheme.primary),
        ],
      ),
    );
  }
}
