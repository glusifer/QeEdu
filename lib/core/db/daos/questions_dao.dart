import 'package:drift/drift.dart';
import '../qe_database.dart';
import '../tables.dart';

part 'questions_dao.g.dart';

@DriftAccessor(tables: [Questions, ReviewStates])
class QuestionsDao extends DatabaseAccessor<QeDatabase> with _$QuestionsDaoMixin {
  QuestionsDao(super.db);

  Stream<List<Question>> watchQuestionsForPack(int packId) {
    return (select(questions)..where((t) => t.packId.equals(packId))).watch();
  }

  Future<int> insertQuestion(QuestionsCompanion question) {
    return into(questions).insert(question);
  }
}
