import 'package:qe_edu/core/db/qe_database.dart';

class ChapterDetailStats {
  final Topic topic;
  final int totalQuestions;
  final int due;
  final int weak;
  final int mastered;
  final double? accuracy;

  const ChapterDetailStats({
    required this.topic,
    required this.totalQuestions,
    required this.due,
    required this.weak,
    required this.mastered,
    this.accuracy,
  });
}
