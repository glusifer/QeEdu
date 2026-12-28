import 'package:drift/drift.dart';
import '../qe_database.dart';
import '../tables.dart';

part 'questions_dao.g.dart';

class QuestionWithTopic {
  final Question question;
  final Topic topic;

  QuestionWithTopic(this.question, this.topic);
}

/// Which questions of a pack to list; null means all.
typedef QuestionFilter = ({int packId, int? topicId, String? qtype});

@DriftAccessor(tables: [Questions, ReviewStates, Topics])
class QuestionsDao extends DatabaseAccessor<QeDatabase>
    with _$QuestionsDaoMixin {
  QuestionsDao(super.db);

  Expression<bool> _matches(QuestionFilter filter) => Expression.and([
    questions.packId.equals(filter.packId),
    questions.isActive.equals(true),
    if (filter.topicId case final id?) questions.topicId.equals(id),
    if (filter.qtype case final type?) questions.qtype.equals(type),
  ]);

  Stream<int> watchCount(QuestionFilter filter) {
    final count = questions.id.count();
    final query = selectOnly(questions)
      ..addColumns([count])
      ..where(_matches(filter));
    return query.map((row) => row.read(count)!).watchSingle();
  }

  /// The question types that occur in a pack.
  Future<List<String>> getTypes(int packId) {
    final query = selectOnly(questions, distinct: true)
      ..addColumns([questions.qtype])
      ..where(_matches((packId: packId, topicId: null, qtype: null)))
      ..orderBy([OrderingTerm.asc(questions.qtype)]);
    return query.map((row) => row.read(questions.qtype)!).get();
  }

  /// Part of a pack's questions. A pack can hold 50,000 of them, which don't
  /// fit into memory together (audit C-31).
  Stream<List<QuestionWithTopic>> watchPage(
    QuestionFilter filter, {
    required int limit,
    required int offset,
  }) {
    final query =
        select(
            questions,
          ).join([innerJoin(topics, topics.id.equalsExp(questions.topicId))])
          ..where(_matches(filter))
          ..orderBy([OrderingTerm.asc(questions.id)])
          ..limit(limit, offset: offset);
    return query
        .map(
          (row) => QuestionWithTopic(
            row.readTable(questions),
            row.readTable(topics),
          ),
        )
        .watch();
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

  Stream<QuestionWithTopic?> watchWithTopic(int id) =>
      (select(questions).join([
            innerJoin(topics, topics.id.equalsExp(questions.topicId)),
          ])..where(questions.id.equals(id)))
          .map(
            (row) => QuestionWithTopic(
              row.readTable(questions),
              row.readTable(topics),
            ),
          )
          .watchSingleOrNull();

  Future<int> insertQuestion(QuestionsCompanion question) {
    return into(questions).insert(question);
  }
}
