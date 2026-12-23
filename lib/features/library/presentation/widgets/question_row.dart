import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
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

    final noteAsync = ref.watch(questionNoteProvider(q.id));
    final hasNote = noteAsync.valueOrNull?.isNotEmpty ?? false;
    final isStarred = ref.watch(isStarredProvider(q.id)).valueOrNull ?? false;

    return ListTile(
      onTap: onTap,
      title: Text(
        formatQuestionUid(q.questionUid),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${t.name} • ${q.qtype}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasNote) const Icon(Icons.note, size: 16, color: Colors.blue),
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
            onPressed: () async {
              await ref.read(collectionsRepositoryProvider).toggleStarred(q.id);
              ref.invalidate(isStarredProvider(q.id));
              ref.invalidate(collectionsStreamProvider);
            },
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      isThreeLine: false,
    );
  }
}
