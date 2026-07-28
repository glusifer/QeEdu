import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/notes/data/notes_repository.dart';

void main() {
  late QeDatabase database;
  late NotesRepository repo;

  // ── helpers ──────────────────────────────────────────────────────────────
  Future<int> insertPack() => database
      .into(database.packs)
      .insert(
        PacksCompanion.insert(
          packUid: 'pack-notes-test',
          title: 'Notes Test Pack',
          schemaVersion: 1,
          questionCount: 0,
          importedAt: 0,
          updatedAt: 0,
        ),
      );

  Future<int> insertTopic(int packId) => database
      .into(database.topics)
      .insert(
        TopicsCompanion.insert(
          packId: packId,
          name: 'Corrosion Mechanisms',
          sortOrder: 1,
        ),
      );

  Future<int> insertQuestion(int packId, int topicId) => database
      .into(database.questions)
      .insert(
        QuestionsCompanion.insert(
          packId: packId,
          topicId: topicId,
          questionUid: 'Q-001',
          contentHash: 'abc',
          qtype: 'mcq',
          stem: 'What causes galvanic corrosion?',
          optionsJson: '["A","B"]',
          correctJson: '["A"]',
          explanation: const Value(
            'Contact between dissimilar metals in an electrolyte.',
          ),
        ),
      );

  setUp(() {
    database = QeDatabase.forTesting(NativeDatabase.memory());
    repo = NotesRepository(database, const SystemClock());
  });

  tearDown(() async => database.close());

  // ── CRUD ─────────────────────────────────────────────────────────────────
  group('CRUD', () {
    test('saveNote → getNoteForQuestion round-trip', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);

      await repo.saveNote(qId, 'Two dissimilar metals');
      final body = await repo.getNoteForQuestion(qId);
      expect(body, 'Two dissimilar metals');
    });

    test('saveNote overwrites existing note', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);

      await repo.saveNote(qId, 'First version');
      await repo.saveNote(qId, 'Second version');
      final body = await repo.getNoteForQuestion(qId);
      expect(body, 'Second version');
    });

    test('saveNote with empty body deletes note', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);

      await repo.saveNote(qId, 'Temporary note');
      await repo.saveNote(qId, '   ');
      final body = await repo.getNoteForQuestion(qId);
      expect(body, isNull);
    });

    test('watchNotesForPack streams correct items', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);

      await repo.saveNote(qId, 'Galvanic series note');
      final notes = await repo.watchNotesForPack(packId).first;

      expect(notes.length, 1);
      expect(notes.first.note.body, 'Galvanic series note');
      expect(notes.first.question.questionUid, 'Q-001');
      expect(notes.first.topic.name, 'Corrosion Mechanisms');
    });

    test('watchNotesForPack excludes notes from other packs', () async {
      final packA = await insertPack();
      final topicA = await insertTopic(packA);
      final qA = await insertQuestion(packA, topicA);
      await repo.saveNote(qA, 'Pack A note');

      final packB = await database
          .into(database.packs)
          .insert(
            PacksCompanion.insert(
              packUid: 'pack-B',
              title: 'Pack B',
              schemaVersion: 1,
              questionCount: 0,
              importedAt: 0,
              updatedAt: 0,
            ),
          );

      final notesForB = await repo.watchNotesForPack(packB).first;
      expect(notesForB, isEmpty);
    });
  });

  // ── FTS ──────────────────────────────────────────────────────────────────
  group('FTS', () {
    test('FTS hit on note body', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);
      await repo.saveNote(
        qId,
        'galvanic corrosion occurs at bimetallic joints',
      );

      final rows = await database
          .customSelect(
            "SELECT rowid FROM question_notes_fts WHERE body MATCH 'galvanic'",
          )
          .get();
      expect(rows, isNotEmpty);
    });

    test('FTS miss after note deleted', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);
      await repo.saveNote(qId, 'galvanic corrosion details');

      await repo.saveNote(qId, '');

      final rows = await database
          .customSelect(
            "SELECT rowid FROM question_notes_fts WHERE body MATCH 'galvanic'",
          )
          .get();
      expect(rows, isEmpty);
    });

    test('FTS updated after note edit', () async {
      final packId = await insertPack();
      final topicId = await insertTopic(packId);
      final qId = await insertQuestion(packId, topicId);
      await repo.saveNote(qId, 'cathodic protection basics');
      await repo.saveNote(qId, 'impressed current systems');

      final oldHit = await database
          .customSelect(
            "SELECT rowid FROM question_notes_fts WHERE body MATCH 'cathodic'",
          )
          .get();
      final newHit = await database
          .customSelect(
            "SELECT rowid FROM question_notes_fts WHERE body MATCH 'impressed'",
          )
          .get();

      expect(oldHit, isEmpty, reason: 'old term should be evicted from FTS');
      expect(newHit, isNotEmpty, reason: 'new term should be indexed');
    });
  });
}
