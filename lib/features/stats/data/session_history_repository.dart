import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/tables.dart' show SessionRowState;
import 'package:qe_edu/features/learning/domain/question_review_item.dart';

class SessionHistoryRepository {
  final QeDatabase db;
  const SessionHistoryRepository(this.db);

  /// Returns session duration in ms, or null if session never ended.
  static int? durationMs(Session s) =>
      s.endedAt != null ? s.endedAt! - s.startedAt : null;

  /// All finished sessions, most recent first.
  Future<List<Session>> getFinishedSessions() async {
    final query = db.select(db.sessions)
      ..where((t) => t.state.equals(SessionRowState.finished.name))
      ..orderBy([
        (t) => OrderingTerm(expression: t.startedAt, mode: OrderingMode.desc),
      ]);
    return query.get();
  }

  /// Reconstruct the review items for a past session by joining review_log and questions.
  Future<List<QuestionReviewItem>> getSessionReviewItems(int sessionId) async {
    final query =
        db.select(db.reviewLog).join([
            innerJoin(
              db.questions,
              db.questions.id.equalsExp(db.reviewLog.questionId),
            ),
          ])
          ..where(db.reviewLog.sessionId.equals(sessionId))
          ..orderBy([
            OrderingTerm(
              expression: db.reviewLog.reviewedAt,
              mode: OrderingMode.asc,
            ),
          ]);

    final rows = await query.get();

    return rows.map((row) {
      final question = row.readTable(db.questions);
      final logEntry = row.readTable(db.reviewLog);

      return QuestionReviewItem(
        question: question,
        isCorrect: logEntry.wasCorrect,
        selectedIndices:
            const [], // Historical data does not store selected indices
        responseMs: logEntry.responseMs,
      );
    }).toList();
  }
}
