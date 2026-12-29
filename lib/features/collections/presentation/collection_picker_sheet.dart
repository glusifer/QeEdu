import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/collections/presentation/collections_screen.dart';

/// Puts a question into the learner's own collections, or takes it out. The
/// star button does the same for the Starred collection.
class CollectionPickerSheet extends ConsumerWidget {
  final int questionId;

  const CollectionPickerSheet({super.key, required this.questionId});

  static Future<void> show(BuildContext context, int questionId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => CollectionPickerSheet(questionId: questionId),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = [
      for (final c
          in ref.watch(collectionsStreamProvider).valueOrNull ??
              const <CollectionWithCount>[])
        if (!c.collection.isSystem) c.collection,
    ];
    final chosen =
        ref.watch(questionCollectionsProvider(questionId)).valueOrNull ??
        const <int>{};
    final repo = ref.read(collectionsRepositoryProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                context.l10n.addToCollection,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final collection in own)
              CheckboxListTile(
                title: Text(collection.name),
                value: chosen.contains(collection.id),
                onChanged: (checked) => checked ?? false
                    ? repo.addQuestion(collection.id, questionId)
                    : repo.removeQuestion(collection.id, questionId),
              ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(context.l10n.newCollection),
              onTap: () async {
                final id = await CollectionsScreen.createCollectionDialog(
                  context,
                  ref,
                );
                if (id != null) await repo.addQuestion(id, questionId);
              },
            ),
          ],
        ),
      ),
    );
  }
}
