import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_row.dart';

class CollectionDetailScreen extends ConsumerWidget {
  final int collectionId;
  final String title;

  const CollectionDetailScreen({
    super.key,
    required this.collectionId,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionsAsync = ref.watch(collectionQuestionsProvider(collectionId));

    return Scaffold(
      appBar: QeAppBar(title: title),
      body: questionsAsync.when(
        data: (questions) {
          if (questions.isEmpty) {
            return const Center(
              child: QeEmptyState(
                icon: Icons.bookmark_border,
                title: 'Empty Collection',
                hint: 'Star a question from Browse Questions to add it here.',
              ),
            );
          }
          return ListView.builder(
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final qt = questions[index];
              return QuestionRow(
                questionWithTopic: qt,
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) =>
                      QuestionPreviewSheet(questionWithTopic: qt),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: questionsAsync.valueOrNull?.isNotEmpty ?? false
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Practice'),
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
