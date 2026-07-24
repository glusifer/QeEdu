import 'package:flutter/material.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';

class QuestionRow extends StatelessWidget {
  final QuestionWithTopic questionWithTopic;
  final VoidCallback onTap;

  const QuestionRow({
    super.key,
    required this.questionWithTopic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final q = questionWithTopic.question;
    final t = questionWithTopic.topic;

    return ListTile(
      onTap: onTap,
      title: Text(
        q.questionUid,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${t.name} • ${q.qtype}'),
      trailing: const Icon(Icons.chevron_right),
      isThreeLine: false,
    );
  }
}
