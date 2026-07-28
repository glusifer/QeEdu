import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

class PackDetailScreen extends ConsumerWidget {
  final int packId;

  const PackDetailScreen({super.key, required this.packId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packsAsync = ref.watch(packsStreamProvider);
    final statsAsync = ref.watch(chapterStatsProvider(packId));
    final theme = Theme.of(context);

    return packsAsync.when(
      data: (packs) {
        final pack = packs.where((p) => p.id == packId).firstOrNull;
        if (pack == null) {
          return const Scaffold();
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(pack.title),
                floating: true,
                actions: [
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDelete(context, ref, pack.id, pack.title);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(context.l10n.deletePack),
                      ),
                    ],
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pack.title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (pack.certification.isNotEmpty)
                            Chip(
                              label: Text(pack.certification),
                              shape: const StadiumBorder(),
                              side: BorderSide.none,
                              backgroundColor:
                                  theme.colorScheme.tertiaryContainer,
                              labelStyle: TextStyle(
                                color: theme.colorScheme.onTertiaryContainer,
                              ),
                            ),
                          if (pack.author.isNotEmpty)
                            Chip(
                              label: Text(pack.author),
                              shape: const StadiumBorder(),
                              side: BorderSide.none,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (pack.overview.isNotEmpty) ...[
                        Text(pack.overview, style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 24),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                shape: const RoundedRectangleBorder(
                                  borderRadius: QeBorderRadius.round,
                                ),
                                minimumSize: const Size(0, 48),
                              ),
                              onPressed: () {
                                final totalPackQuestions = statsAsync
                                    .asData
                                    ?.value
                                    .fold<int>(
                                      0,
                                      (sum, c) => sum + c.totalQuestions,
                                    );
                                showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) => SessionSetupSheet(
                                    mode: 'custom',
                                    packId: pack.id,
                                    maxAvailable: totalPackQuestions,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Practice All'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                shape: const RoundedRectangleBorder(
                                  borderRadius: QeBorderRadius.round,
                                ),
                                minimumSize: const Size(0, 48),
                              ),
                              onPressed: () {
                                context.push(
                                  '/${QeRoutes.library}/${pack.id}/questions',
                                );
                              },
                              icon: const Icon(Icons.list),
                              label: const Text('Browse Questions'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: QeBorderRadius.round,
                          ),
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        onPressed: () => context.push(
                          '/${QeRoutes.library}/${pack.id}/notes',
                        ),
                        icon: const Icon(Icons.notes_rounded),
                        label: const Text('My Notes'),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Chapters',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              statsAsync.when(
                data: (chapterStats) {
                  if (chapterStats.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No chapters found.'),
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final stats = chapterStats[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: InkWell(
                          borderRadius: QeBorderRadius.lg,
                          onTap: () {
                            context.push(
                              '/${QeRoutes.library}/$packId/chapter/${stats.topic.id}',
                            );
                          },
                          child: QePanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stats.topic.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${stats.totalQuestions} Qs • ${stats.masteryPercent.toStringAsFixed(0)}% Mastered • ${stats.weakQuestions} Weak',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }, childCount: chapterStats.length),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, s) => SliverToBoxAdapter(
                  child: Center(child: Text('Error loading chapters: $e')),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        appBar: QeAppBar(title: 'Loading...'),
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => Scaffold(
        appBar: const QeAppBar(title: 'Error'),
        body: Center(child: Text(e.toString())),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    int id,
    String title,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deletePack),
        content: Text(
          'Are you sure you want to delete "$title"? This will remove all associated questions and progress.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await ref.read(libraryRepositoryProvider).deletePack(id);
      if (context.mounted) {
        context.pop();
      }
    }
  }
}
