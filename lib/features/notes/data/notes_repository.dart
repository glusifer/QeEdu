import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(ref.watch(dbProvider), ref.watch(clockProvider));
});

class NotesRepository {
  final QeDatabase db;
  final Clock clock;

  const NotesRepository(this.db, this.clock);

  Future<String?> getNoteForQuestion(int questionId) async {
    final note = await (db.select(
      db.questionNotes,
    )..where((t) => t.questionId.equals(questionId))).getSingleOrNull();
    return note?.body;
  }

  Future<void> saveNote(int questionId, String body) async {
    final now = clock.now().millisecondsSinceEpoch;

    if (body.trim().isEmpty) {
      await (db.delete(
        db.questionNotes,
      )..where((t) => t.questionId.equals(questionId))).go();
      return;
    }

    await db
        .into(db.questionNotes)
        .insertOnConflictUpdate(
          QuestionNote(questionId: questionId, body: body, updatedAt: now),
        );
  }
}

final questionNoteProvider = FutureProvider.family<String?, int>((
  ref,
  questionId,
) {
  final repo = ref.watch(notesRepositoryProvider);
  return repo.getNoteForQuestion(questionId);
});
