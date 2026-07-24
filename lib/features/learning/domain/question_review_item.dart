import 'package:qe_edu/core/db/qe_database.dart';

class QuestionReviewItem {
  final Question question;
  final bool isCorrect;
  final List<int> selectedIndices;
  final int responseMs;

  const QuestionReviewItem({
    required this.question,
    required this.isCorrect,
    required this.selectedIndices,
    required this.responseMs,
  });
}
