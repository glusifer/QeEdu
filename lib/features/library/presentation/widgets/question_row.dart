import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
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

    return ListTile(
      onTap: onTap,
      title: Text(
        q.questionUid,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${t.name} • ${q.qtype}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasNote) const Icon(Icons.note, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right),
        ],
      ),
      isThreeLine: false,
    );
  }
}
