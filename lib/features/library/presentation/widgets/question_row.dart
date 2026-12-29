import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/question_uid_formatter.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/notes/data/notes_repository.dart';

class QuestionRow extends ConsumerWidget {
  final QuestionWithTopic questionWithTopic;
  final VoidCallback onTap;

  const QuestionRow({
    super.key,
    required this.questionWithTopic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = questionWithTopic.question;
    final t = questionWithTopic.topic;

    final hasNote = ref.watch(hasNoteProvider(q.id));
    final isStarred = ref.watch(isStarredProvider(q.id));

    return ListTile(
      onTap: onTap,
      title: Text(
        q.stem,
        textDirection: contentDirection(q.stem),
        textAlign: contentAlign(context),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${formatQuestionUid(context.l10n, q.questionUid)} • ${t.name}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasNote)
            Icon(
              Icons.note,
              size: 16,
              color: Theme.of(context).colorScheme.secondary,
            ),
          const SizedBox(width: 4),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
              isStarred ? Icons.star : Icons.star_border,
              size: 20,
              color: isStarred ? Theme.of(context).colorScheme.primary : null,
            ),
            tooltip: isStarred
                ? context.l10n.removeFromStarred
                : context.l10n.addToStarred,
            onPressed: () =>
                ref.read(collectionsRepositoryProvider).toggleStarred(q.id),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      isThreeLine: false,
    );
  }
}
