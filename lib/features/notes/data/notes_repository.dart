import 'package:drift/drift.dart' show innerJoin, OrderingTerm, OrderingMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(ref.watch(dbProvider), ref.watch(clockProvider));
});

/// Bundles a note with its owning question and topic — used by [NotesScreen].
class NoteWithQuestion {
  final QuestionNote note;
  final Question question;
  final Topic topic;

  const NoteWithQuestion({
    required this.note,
    required this.question,
    required this.topic,
  });
}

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

  /// Streams all notes for [packId], newest first, joined with question+topic.
  Stream<List<NoteWithQuestion>> watchNotesForPack(int packId) {
    final query =
        db.select(db.questionNotes).join([
            innerJoin(
              db.questions,
              db.questions.id.equalsExp(db.questionNotes.questionId),
            ),
            innerJoin(db.topics, db.topics.id.equalsExp(db.questions.topicId)),
          ])
          ..where(db.questions.packId.equals(packId))
          ..orderBy([
            OrderingTerm(
              expression: db.questionNotes.updatedAt,
              mode: OrderingMode.desc,
            ),
          ]);

    return query.watch().map(
      (rows) => rows
          .map(
            (r) => NoteWithQuestion(
              note: r.readTable(db.questionNotes),
              question: r.readTable(db.questions),
              topic: r.readTable(db.topics),
            ),
          )
          .toList(),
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

/// Streams all [NoteWithQuestion] for a pack, refreshing on any note change.
final allNotesProvider = StreamProvider.family<List<NoteWithQuestion>, int>((
  ref,
  packId,
) {
  return ref.watch(notesRepositoryProvider).watchNotesForPack(packId);
});
