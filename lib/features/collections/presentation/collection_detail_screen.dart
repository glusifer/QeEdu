import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/collections/presentation/collections_screen.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_row.dart';

class CollectionDetailScreen extends ConsumerWidget {
  final int collectionId;

  const CollectionDetailScreen({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionsAsync = ref.watch(collectionQuestionsProvider(collectionId));

    final collection = ref
        .watch(collectionsStreamProvider)
        .valueOrNull
        ?.where((c) => c.collection.id == collectionId)
        .firstOrNull
        ?.collection;

    return Scaffold(
      appBar: QeAppBar(
        title: collection == null ? '' : collectionName(context, collection),
      ),
      body: questionsAsync.when(
        data: (questions) {
          if (questions.isEmpty) {
            return Center(
              child: QeEmptyState(
                icon: Icons.bookmark_border,
                title: context.l10n.emptyCollection,
                hint: collection?.isSystem ?? true
                    ? context.l10n.emptyCollectionHint
                    : context.l10n.emptyOwnCollectionHint,
              ),
            );
          }
          return ListView.builder(
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final qt = questions[index];
              return QuestionRow(
                questionWithTopic: qt,
                onTap: () => QuestionPreviewSheet.show(context, qt),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text(context.l10n.errorWithDetails(e.toString()))),
      ),
      floatingActionButton: questionsAsync.valueOrNull?.isNotEmpty ?? false
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.play_arrow),
              label: Text(context.l10n.practice),
              onPressed: () async {
                final ids = await ref
                    .read(collectionsRepositoryProvider)
                    .getQuestionIds(collectionId);
                if (ids.isEmpty || !context.mounted) return;
                unawaited(
                  context.pushNamed(
                    QeRoutes.session,
                    extra: {'mode': 'collection', 'questionIds': ids},
                  ),
                );
              },
            )
          : null,
    );
  }
}
