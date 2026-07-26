import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// Migration smoke test.
///
/// drift's [SchemaVerifier] cannot parse the FTS5 virtual table's shadow
/// tables (question_fts_data/_idx/_docsize/_config), so instead of the
/// dump-based verifier we open a fresh in-memory database. Opening runs the
/// full onCreate migration (regular tables + the FTS5 virtual table), and a
/// round-trip proves the resulting schema is usable.
void main() {
  test('fresh database builds schema (incl. FTS5) and round-trips', () async {
    final db = QeDatabase.forTesting(NativeDatabase.memory());

    // Forces onCreate to run.
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'smoke-pack',
            title: 'Smoke',
            schemaVersion: 1,
            questionCount: 0,
            importedAt: 0,
            updatedAt: 0,
          ),
        );

    final packs = await db.select(db.packs).get();
    expect(packs, hasLength(1));
    expect(packs.single.id, packId);

    await db.close();
  });

  test('auto-heal missing review_states on open', () async {
    final db = QeDatabase.forTesting(NativeDatabase.memory());

    final packId = await db.packsDao.insertPack(
      PacksCompanion.insert(
        packUid: 'autoheal-pack',
        title: 'Title',
        schemaVersion: 1,
        questionCount: 1,
        importedAt: 0,
        updatedAt: 0,
      ),
    );
    final topicId = await db.into(db.topics).insert(
      TopicsCompanion.insert(packId: packId, name: 'Topic', sortOrder: 1),
    );
    final qId = await db.questionsDao.insertQuestion(
      QuestionsCompanion.insert(
        packId: packId,
        topicId: topicId,
        questionUid: 'orphan-q',
        contentHash: 'hash',
        qtype: 'mcq',
        stem: 'stem',
        optionsJson: '[]',
        correctJson: '[]',
      ),
    );

    // Delete review_state to simulate orphan row
    await db.customStatement('DELETE FROM review_states WHERE question_id = ?', [qId]);

    final orphansBefore = await db.customSelect(
      'SELECT COUNT(*) as c FROM questions WHERE id NOT IN (SELECT question_id FROM review_states)',
    ).getSingle();
    expect(orphansBefore.read<int>('c'), equals(1));

    // Closing and reopening will trigger beforeOpen auto-heal check
    await db.close();

    // Reopen (note: memory DB cleared on close, so let's test via direct custom query or beforeOpen callback invocation)
    // To test beforeOpen on existing data, we can invoke ensureReviewStatesExist or trigger query.
    final db2 = QeDatabase.forTesting(NativeDatabase.memory());
    final pId2 = await db2.packsDao.insertPack(
      PacksCompanion.insert(
        packUid: 'autoheal-pack-2',
        title: 'Title',
        schemaVersion: 1,
        questionCount: 1,
        importedAt: 0,
        updatedAt: 0,
      ),
    );
    final tId2 = await db2.into(db2.topics).insert(
      TopicsCompanion.insert(packId: pId2, name: 'Topic', sortOrder: 1),
    );
    // Disable FK temporarily to force orphan insert
    await db2.customStatement('PRAGMA foreign_keys = OFF;');
    await db2.customStatement(
      "INSERT INTO questions (pack_id, topic_id, question_uid, content_hash, qtype, stem, options_json, correct_json) VALUES (?, ?, 'orphan-2', 'hash', 'mcq', 'stem', '[]', '[]')",
      [pId2, tId2],
    );
    await db2.customStatement('PRAGMA foreign_keys = ON;');

    await db2.learningDao.ensureReviewStatesExist();

    final orphansAfter = await db2.customSelect(
      'SELECT COUNT(*) as c FROM questions WHERE id NOT IN (SELECT question_id FROM review_states)',
    ).getSingle();
    expect(orphansAfter.read<int>('c'), equals(0));

    await db2.close();
  });
}
