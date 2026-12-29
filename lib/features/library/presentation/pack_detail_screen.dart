import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/large_text.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/backup/presentation/restore_and_restart.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/media/data/media_store.dart';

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
          return Scaffold(
            appBar: QeAppBar(title: context.l10n.library),
            body: QeEmptyState(
              icon: Icons.inventory_2_outlined,
              title: context.l10n.packNotFound,
              hint: context.l10n.packNotFoundHint,
            ),
          );
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                context.push('/${QeRoutes.library}/${pack.id}/words/new'),
            icon: const Icon(Icons.add),
            label: Text(context.l10n.addWord),
          ),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(
                  pack.title,
                  textDirection: contentDirection(pack.title),
                  textAlign: contentAlign(context),
                ),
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
                        textDirection: contentDirection(pack.title),
                        textAlign: contentAlign(context),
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
                      _PackActions(
                        practice: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            shape: const RoundedRectangleBorder(
                              borderRadius: QeBorderRadius.round,
                            ),
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: () {
                            final totalPackQuestions = statsAsync.asData?.value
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
                          label: Text(context.l10n.practiceAll),
                        ),
                        browse: OutlinedButton.icon(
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
                          label: Text(context.l10n.browseQuestions),
                        ),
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
                        label: Text(context.l10n.myNotes),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        context.l10n.chapters,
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
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(context.l10n.noChaptersFound),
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
                                  context.l10n.chapterStatsLine(
                                    stats.totalQuestions,
                                    stats.masteryPercent.toStringAsFixed(0),
                                    stats.weakQuestions,
                                  ),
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
                  child: Center(
                    child: Text(
                      context.l10n.errorLoadingChapters(e.toString()),
                    ),
                  ),
                ),
              ),
              // Room to scroll the last chapter out from under the button.
              const SliverPadding(padding: EdgeInsets.only(bottom: 88)),
            ],
          ),
        );
      },
      loading: () => Scaffold(
        appBar: QeAppBar(title: context.l10n.loading),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => Scaffold(
        appBar: QeAppBar(title: context.l10n.error),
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
        content: Text(context.l10n.deletePackConfirmation(title)),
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

    if (confirm != true || !context.mounted) return;

    // Outlives this screen, which closes once the pack is gone.
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    final safety = ref.read(safetyBackupProvider);
    final library = ref.read(libraryRepositoryProvider);
    final media = ref.read(mediaStoreProvider);
    final db = ref.read(dbProvider);
    final copy = await runWithProgress(
      context,
      context.l10n.deletingPack,
      () async {
        final copy = await safety.create();
        await library.deletePack(id);
        await media.collectGarbage(db);
        return copy;
      },
    );
    if (context.mounted) context.pop();
    if (!rootContext.mounted) return;
    QeSnack.show(
      rootContext,
      rootContext.l10n.packDeleted(title),
      action: copy == null
          ? null
          : SnackBarAction(
              label: rootContext.l10n.undo,
              onPressed: () => undoToSafetyCopy(rootContext, copy),
            ),
    );
  }
}

/// The two main buttons: side by side, or below each other when the text is
/// large.
class _PackActions extends StatelessWidget {
  final Widget practice;
  final Widget browse;

  const _PackActions({required this.practice, required this.browse});

  @override
  Widget build(BuildContext context) => context.hasLargeText
      ? Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [practice, browse],
        )
      : Row(
          spacing: 8,
          children: [
            Expanded(child: practice),
            Expanded(child: browse),
          ],
        );
}
