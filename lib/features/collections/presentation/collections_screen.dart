import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';

/// Lists user-created collections (plus the implicit "Starred" bucket).
/// Embedded as the "Collections" segment of the Library screen.
/// The name to show: the star button's own collection is named in the
/// learner's language.
String collectionName(BuildContext context, Collection collection) =>
    collection.isSystem ? context.l10n.starred : collection.name;

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionsAsync = ref.watch(collectionsStreamProvider);

    return collectionsAsync.when(
      data: (collections) {
        if (collections.isEmpty) {
          return Center(
            child: QeEmptyState(
              icon: Icons.bookmark_border,
              title: context.l10n.noCollectionsYet,
              hint: context.l10n.noCollectionsYetHint,
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: collections.length,
          itemBuilder: (context, index) {
            final c = collections[index];
            final isSystem = c.collection.isSystem;
            final name = collectionName(context, c.collection);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: const RoundedRectangleBorder(
                borderRadius: QeBorderRadius.lg,
              ),
              child: ListTile(
                leading: Icon(isSystem ? Icons.star : Icons.bookmark),
                title: Text(name),
                subtitle: Text(
                  context.l10n.collectionQuestionCount(c.questionCount),
                ),
                trailing: isSystem
                    ? const Icon(Icons.chevron_right)
                    : IconButton(
                        icon: const Icon(Icons.more_vert),
                        tooltip: context.l10n.manageCollection,
                        onPressed: () => _showManageSheet(context, ref, c),
                      ),
                onTap: () => context.push(
                  '/${QeRoutes.library}/collections/${c.collection.id}',
                ),
                onLongPress: isSystem
                    ? null
                    : () => _showManageSheet(context, ref, c),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          Center(child: Text(context.l10n.errorWithDetails(e.toString()))),
    );
  }

  /// Returns the new collection's id, or null when cancelled.
  static Future<int?> createCollectionDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.l10n.newCollection),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(labelText: c.l10n.collectionName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, null),
            child: Text(c.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, controller.text.trim()),
            child: Text(c.l10n.create),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return null;
    return ref.read(collectionsRepositoryProvider).createCollection(name);
  }

  void _showManageSheet(
    BuildContext context,
    WidgetRef ref,
    CollectionWithCount c,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(context.l10n.rename),
              onTap: () async {
                Navigator.pop(context);
                final controller = TextEditingController(
                  text: c.collection.name,
                );
                final name = await showDialog<String>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(ctx.l10n.renameCollection),
                    content: TextField(
                      controller: controller,
                      autofocus: true,
                      maxLength: 60,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, null),
                        child: Text(ctx.l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () =>
                            Navigator.pop(ctx, controller.text.trim()),
                        child: Text(ctx.l10n.save),
                      ),
                    ],
                  ),
                );
                if (name != null && name.isNotEmpty) {
                  await ref
                      .read(collectionsRepositoryProvider)
                      .renameCollection(c.collection.id, name);
                }
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                context.l10n.delete,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () async {
                final confirmed = await QeConfirmDialog.show(
                  context,
                  title: context.l10n.deleteNamed(c.collection.name),
                  content: context.l10n.deleteCollectionHint,
                  confirmLabel: context.l10n.delete,
                  isDestructive: true,
                );
                if (!confirmed || !context.mounted) return;
                Navigator.pop(context);
                await ref
                    .read(collectionsRepositoryProvider)
                    .deleteCollection(c.collection.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
