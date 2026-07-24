import 'package:qe_edu/core/db/qe_database.dart';

class ChapterStats {
  final Topic topic;
  final int totalQuestions;
  final int weakQuestions;
  final int masteredQuestions;

  double get masteryPercent =>
      totalQuestions > 0 ? (masteredQuestions / totalQuestions) * 100 : 0.0;

  const ChapterStats({
    required this.topic,
    required this.totalQuestions,
    required this.weakQuestions,
    required this.masteredQuestions,
  });
}
