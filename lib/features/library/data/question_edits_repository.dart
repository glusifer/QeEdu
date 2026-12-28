import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/library/domain/question_text.dart';

final questionEditsRepositoryProvider = Provider<QuestionEditsRepository>(
  (ref) =>
      QuestionEditsRepository(ref.watch(dbProvider), ref.watch(clockProvider)),
);

/// A question as it is now; null once it is deleted.
final questionProvider = StreamProvider.autoDispose
    .family<QuestionWithTopic?, int>(
      (ref, id) => ref.watch(dbProvider).questionsDao.watchWithTopic(id),
    );

/// The pack's version of a question the learner changed, or null.
final packVersionProvider = StreamProvider.autoDispose
    .family<QuestionText?, int>(
      (ref, id) => ref.watch(questionEditsRepositoryProvider).watchOriginal(id),
    );

/// The learner's changes to questions of a pack.
class QuestionEditsRepository {
  const QuestionEditsRepository(this._db, this._clock);

  final QeDatabase _db;
  final Clock _clock;

  SimpleSelectStatement<$QuestionRevisionsTable, QuestionRevision> _original(
    int questionId,
  ) =>
      _db.select(_db.questionRevisions)
        ..where((r) => r.questionId.equals(questionId));

  Stream<QuestionText?> watchOriginal(int questionId) => _original(questionId)
      .watchSingleOrNull()
      .map((r) => r == null ? null : QuestionText.decode(r.contentJson));

  /// Gives the question a new [text]. It stays the same question, so it keeps
  /// its schedule. The pack's version is kept as long as the two differ.
  Future<void> save(int questionId, QuestionText text) =>
      _db.transaction(() async {
        final now = _clock.now().millisecondsSinceEpoch;
        final question = await (_db.select(
          _db.questions,
        )..where((q) => q.id.equals(questionId))).getSingle();
        final kept = await _original(questionId).getSingleOrNull();
        final original = kept == null
            ? QuestionText.of(question)
            : QuestionText.decode(kept.contentJson);

        if (text.sameAs(original)) {
          await (_db.delete(
            _db.questionRevisions,
          )..where((r) => r.questionId.equals(questionId))).go();
        } else if (kept == null) {
          await _db
              .into(_db.questionRevisions)
              .insert(
                QuestionRevisionsCompanion.insert(
                  questionId: questionId,
                  rev: 0,
                  contentJson: original.encode(),
                  createdAt: now,
                ),
              );
        }
        await _db
            .update(_db.questions)
            .replace(text.applyTo(question).copyWith(updatedAt: Value(now)));
      });

  /// Goes back to the pack's version, the newest one that was imported.
  Future<void> restore(int questionId) async {
    final kept = await _original(questionId).getSingleOrNull();
    if (kept != null) {
      await save(questionId, QuestionText.decode(kept.contentJson));
    }
  }
}
