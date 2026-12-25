import 'package:drift/drift.dart';
import '../qe_database.dart';
import '../tables.dart';

part 'questions_dao.g.dart';

class QuestionWithTopic {
  final Question question;
  final Topic topic;

  QuestionWithTopic(this.question, this.topic);
}

@DriftAccessor(tables: [Questions, ReviewStates, Topics])
class QuestionsDao extends DatabaseAccessor<QeDatabase>
    with _$QuestionsDaoMixin {
  QuestionsDao(super.db);

  Stream<List<Question>> watchQuestionsForPack(int packId) {
    return (select(
      questions,
    )..where((t) => t.packId.equals(packId) & t.isActive.equals(true))).watch();
  }

  Stream<List<QuestionWithTopic>> watchQuestionsWithTopics(int packId) {
    final query = select(questions).join(
      [innerJoin(topics, topics.id.equalsExp(questions.topicId))],
    )..where(questions.packId.equals(packId) & questions.isActive.equals(true));

    return query.watch().map((rows) {
      return rows.map((row) {
        return QuestionWithTopic(
          row.readTable(questions),
          row.readTable(topics),
        );
      }).toList();
    });
  }

  /// The questions with these [ids], by id.
  Future<Map<int, QuestionWithTopic>> getWithTopics(List<int> ids) async {
    final rows = await (select(questions).join([
      innerJoin(topics, topics.id.equalsExp(questions.topicId)),
    ])..where(questions.id.isIn(ids))).get();
    return {
      for (final row in rows)
        row.readTable(questions).id: QuestionWithTopic(
          row.readTable(questions),
          row.readTable(topics),
        ),
    };
  }

  Future<int> insertQuestion(QuestionsCompanion question) {
    return into(questions).insert(question);
  }
}
