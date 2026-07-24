import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';

class QuestionPreviewSheet extends StatelessWidget {
  final QuestionWithTopic questionWithTopic;

  const QuestionPreviewSheet({super.key, required this.questionWithTopic});

  @override
  Widget build(BuildContext context) {
    final q = questionWithTopic.question;
    final theme = Theme.of(context);

    List<String> options = [];
    try {
      final decoded = jsonDecode(q.optionsJson);
      if (decoded is List) {
        options = decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    List<String> correct = [];
    try {
      final decoded = jsonDecode(q.correctJson);
      if (decoded is List) {
        correct = decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Preview: ${q.questionUid}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          Text(q.stem, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          for (int i = 0; i < options.length; i++)
            _buildOption(
              context,
              String.fromCharCode(65 + i),
              options[i],
              correct.contains(String.fromCharCode(65 + i)),
            ),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Explanation',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(q.explanation),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    String letter,
    String text,
    bool isCorrect,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final success = context.qeColors.qeSuccess;
    final color = isCorrect
        ? success.withValues(alpha: 0.12)
        : Colors.transparent;
    final borderColor = isCorrect ? success : colorScheme.outlineVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor),
        borderRadius: QeBorderRadius.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$letter.',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isCorrect ? success : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: isCorrect ? success : null),
            ),
          ),
          if (isCorrect) Icon(Icons.check_circle, color: success, size: 20),
        ],
      ),
    );
  }
}
