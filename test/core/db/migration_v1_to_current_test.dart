import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:sqlite3/sqlite3.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;
import 'generated/schema_v9.dart' as v9;

/// Upgrades a real v1 database (built from drift_schemas/drift_schema_v1.json)
/// to the current schema and checks that data survives and the result
/// matches a freshly created database (audit F-32).
///
/// Versions 2 to 8 have no schema dump (the history was squashed), so
/// v1 → current exercises every onUpgrade step in order. drift's
/// SchemaVerifier can't parse FTS5 shadow tables, hence the PRAGMA compare.
void main() {
  Map<String, List<String>> describe(Database raw) {
    final tables = raw
        .select(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '%_fts%' "
          'ORDER BY name',
        )
        .map((r) => r['name'] as String);
    return {
      for (final t in tables)
        t: [
          for (final c in raw.select('PRAGMA table_info("$t")'))
            '${c['name']} ${c['type']} notnull=${c['notnull']} pk=${c['pk']}',
        ]..sort(),
    };
  }

  Set<String> objects(Database raw, String type) => raw
      .select(
        'SELECT name FROM sqlite_master WHERE type = ? '
        "AND name NOT LIKE 'sqlite_%'",
        [type],
      )
      .map((r) => r['name'] as String)
      .toSet();

  Future<void> expectSameAsFresh(Database raw) async {
    final freshRaw = sqlite3.openInMemory();
    final fresh = QeDatabase.forTesting(NativeDatabase.opened(freshRaw));
    await fresh.customSelect('SELECT 1').get();
    expect(describe(raw), describe(freshRaw));
    expect(objects(raw, 'index'), objects(freshRaw, 'index'));
    expect(objects(raw, 'trigger'), objects(freshRaw, 'trigger'));
    await fresh.close();
  }

  test('v1 database upgrades to the current schema with data intact', () async {
    final raw = sqlite3.openInMemory();

    // 1. Create the v1 schema and seed it the way v1 wrote data.
    final old = v1.DatabaseAtV1(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await old.customSelect('SELECT 1').get(); // runs v1 onCreate
    raw.execute('''
      INSERT INTO packs (id, pack_uid, title, schema_version, question_count,
                         imported_at, updated_at)
      VALUES (1, 'pack-1', 'Pack', 1, 1, 0, 0);
      INSERT INTO topics (id, pack_id, name, sort_order) VALUES (1, 1, 'T', 0);
      INSERT INTO questions (id, pack_id, topic_id, question_uid, content_hash,
                             qtype, stem, options_json, correct_json)
      VALUES (1, 1, 1, 'q-1', 'h', 'single', 'What is spaced repetition',
              '["a","b"]', '[0]');
      INSERT INTO review_states (question_id, srs_state, interval_days,
                                 consecutive_correct)
      VALUES (1, 'review', 12, 3);
      INSERT INTO sessions (id, started_at, mode, state, queue_json)
      VALUES (1, 0, 'daily', 'finished', '[1]');
      INSERT INTO review_log (question_id, session_id, reviewed_at,
                              was_correct, grade, response_ms, was_new,
                              review_kind)
      VALUES (1, 1, 0, 1, 'good', 4000, 0, 'scheduled');
      INSERT INTO app_meta (key, value) VALUES ('xp_total', '1234');
    ''');
    await old.close();
    expect(raw.userVersion, 1);

    // 2. Open with the current app database: runs onUpgrade 1 → current.
    final db = QeDatabase.forTesting(NativeDatabase.opened(raw));
    final rs = await db.select(db.reviewStates).getSingle();
    expect(raw.userVersion, db.schemaVersion);

    // 3. Data survived, including the v3 rebuild of review_states.
    expect(rs.srsState, 'review');
    expect(rs.intervalDays, 12);
    expect(rs.consecutiveCorrect, 3);
    expect((await db.select(db.reviewLog).getSingle()).responseMs, 4000);
    expect((await db.select(db.questions).getSingle()).questionUid, 'q-1');
    final xp = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('xp_total'))).getSingle();
    expect(xp.value, '1234');

    // v2 backfilled pre-existing questions into full-text search.
    final hits = await db
        .customSelect(
          "SELECT rowid FROM question_fts WHERE question_fts MATCH 'spaced'",
        )
        .get();
    expect(hits, hasLength(1));

    // v3: deleting a question now cascades to its review state.
    await db.customStatement('PRAGMA foreign_keys = ON');
    await (db.delete(db.questions)..where((t) => t.id.equals(1))).go();
    expect(await db.select(db.reviewStates).get(), isEmpty);

    // 4. Same tables, columns, indexes and triggers as a fresh install.
    await expectSameAsFresh(raw);
    await db.close();
  });

  test('v9 database keeps its stars, and marks their collection', () async {
    final raw = sqlite3.openInMemory();
    final old = v9.DatabaseAtV9(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await old.customSelect('SELECT 1').get();
    raw.execute('''
      INSERT INTO packs (id, pack_uid, title, schema_version, question_count,
                         imported_at, updated_at)
      VALUES (1, 'pack-1', 'Pack', 1, 1, 0, 0);
      INSERT INTO topics (id, pack_id, name, sort_order) VALUES (1, 1, 'T', 0);
      INSERT INTO questions (id, pack_id, topic_id, question_uid, content_hash,
                             qtype, stem, options_json, correct_json)
      VALUES (1, 1, 1, 'q-1', 'h', 'single', 'Q', '["a","b"]', '[0]');
      INSERT INTO collections (id, name, created_at, updated_at)
      VALUES (3, 'Mine', 0, 0), (5, 'Starred', 0, 0), (7, 'Starred', 0, 0);
      INSERT INTO collection_items (collection_id, question_id, added_at)
      VALUES (5, 1, 0);
      INSERT INTO sessions (id, started_at, mode, state, queue_json)
      VALUES (1, 0, 'daily', 'active', '[1]');
      INSERT INTO import_batches (id, source_type, source_name, pack_uid,
                                  state, created_at)
      VALUES (1, 'csv', 'pack.csv', 'pack-1', 'committed', 0);
      WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n
                              WHERE i < 5000)
      INSERT INTO staged_questions (batch_id, row_no, canonical_json,
                                    content_hash, validation_json, "action")
      SELECT 1, i, printf('%.1000c', 'x'), 'h', '[]', 'add' FROM n;
    ''');
    int pages() => raw.select('PRAGMA page_count').single.values.single! as int;
    final before = pages();
    // The dump has no full-text tables, triggers or indexes: v9 made those
    // with plain SQL.
    await old.close();

    final db = QeDatabase.forTesting(NativeDatabase.opened(raw));
    final collections = await db.select(db.collections).get();
    expect(
      {for (final c in collections) c.id: c.isSystem},
      {3: false, 5: true, 7: false},
    );
    expect(await db.select(db.collectionItems).get(), hasLength(1));
    expect((await db.select(db.sessions).getSingle()).singleRun, isFalse);
    expect(
      objects(raw, 'index'),
      containsAll([
        'idx_questions_pack_id',
        'idx_questions_topic_id',
        'idx_review_log_session_id',
        'idx_collection_items_question_id',
      ]),
    );
    // The copies that past imports left behind are gone (C-20).
    expect(raw.select('SELECT * FROM staged_questions'), isEmpty);
    expect(pages(), lessThan(before ~/ 5));

    final fresh = sqlite3.openInMemory();
    final freshDb = QeDatabase.forTesting(NativeDatabase.opened(fresh));
    await freshDb.customSelect('SELECT 1').get();
    expect(describe(raw), describe(fresh));
    await freshDb.close();
    await db.close();
  });

  test('v10 database gets the place and size of pictures', () async {
    final raw = sqlite3.openInMemory();
    final old = v10.DatabaseAtV10(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await old.customSelect('SELECT 1').get();
    raw.execute('''
      INSERT INTO packs (id, pack_uid, title, schema_version, question_count,
                         imported_at, updated_at)
      VALUES (1, 'pack-1', 'Pack', 1, 1, 0, 0);
      INSERT INTO topics (id, pack_id, name, sort_order) VALUES (1, 1, 'T', 0);
      INSERT INTO questions (id, pack_id, topic_id, question_uid, content_hash,
                             qtype, stem, options_json, correct_json)
      VALUES (1, 1, 1, 'q-1', 'h', 'single', 'Q', '["a","b"]', '[0]');
      INSERT INTO review_states (question_id, srs_state, interval_days)
      VALUES (1, 'review', 12);
      INSERT INTO attachments (question_id, kind, path, hash, bytes)
      VALUES (1, 'image', 'a.png', 'a', 1);
    ''');
    await old.close();

    final db = QeDatabase.forTesting(NativeDatabase.opened(raw));
    final attachment = await db.select(db.attachments).getSingle();
    expect(attachment.place, 'question');
    expect(attachment.width, isNull);
    expect((await db.select(db.reviewStates).getSingle()).intervalDays, 12);

    final fresh = sqlite3.openInMemory();
    final freshDb = QeDatabase.forTesting(NativeDatabase.opened(fresh));
    await freshDb.customSelect('SELECT 1').get();
    expect(describe(raw), describe(fresh));
    await freshDb.close();
    await db.close();
  });

  test('v12 database keeps every pack in study, with its progress', () async {
    final raw = sqlite3.openInMemory();
    final old = v12.DatabaseAtV12(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await old.customSelect('SELECT 1').get();
    raw.execute('''
      INSERT INTO packs (id, pack_uid, title, schema_version, question_count,
                         imported_at, updated_at)
      VALUES (1, 'pack-1', 'Pack', 1, 1, 0, 0);
      INSERT INTO topics (id, pack_id, name, sort_order) VALUES (1, 1, 'T', 0);
      INSERT INTO questions (id, pack_id, topic_id, question_uid, content_hash,
                             qtype, stem, options_json, correct_json)
      VALUES (1, 1, 1, 'q-1', 'h', 'single', 'Q', '["a","b"]', '[0]');
      INSERT INTO review_states (question_id, srs_state, interval_days)
      VALUES (1, 'review', 12);
    ''');
    await old.close();

    final db = QeDatabase.forTesting(NativeDatabase.opened(raw));
    expect((await db.select(db.packs).getSingle()).isPaused, isFalse);
    expect((await db.select(db.reviewStates).getSingle()).intervalDays, 12);

    final fresh = sqlite3.openInMemory();
    final freshDb = QeDatabase.forTesting(NativeDatabase.opened(fresh));
    await freshDb.customSelect('SELECT 1').get();
    expect(describe(raw), describe(fresh));
    await freshDb.close();
    await db.close();
  });

  test('v11 database reads the pages of an import by index', () async {
    final raw = sqlite3.openInMemory();
    final old = v11.DatabaseAtV11(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await old.customSelect('SELECT 1').get();
    raw.execute('''
      CREATE INDEX idx_staged_questions_batch_id ON staged_questions(batch_id);
      INSERT INTO import_batches (id, source_type, source_name, pack_uid,
                                  state, created_at)
      VALUES (1, 'csv', 'pack.csv', 'pack-1', 'staged', 0);
      INSERT INTO staged_questions (batch_id, row_no, canonical_json,
                                    content_hash, validation_json, "action")
      VALUES (1, 1, '{}', 'h', '[]', 'add');
    ''');
    await old.close();

    final db = QeDatabase.forTesting(NativeDatabase.opened(raw));
    expect(await db.select(db.stagedQuestions).get(), hasLength(1));
    expect(
      objects(raw, 'index'),
      isNot(contains('idx_staged_questions_batch_id')),
    );

    // The query of DiffService.walk: found and sorted by the index.
    final plan = raw
        .select(
          'EXPLAIN QUERY PLAN SELECT * FROM staged_questions '
          'WHERE batch_id = 1 AND row_no > 500 ORDER BY row_no LIMIT 500',
        )
        .map((r) => r['detail'] as String)
        .single;
    expect(plan, contains('idx_staged_questions_batch_row'));

    final fresh = sqlite3.openInMemory();
    final freshDb = QeDatabase.forTesting(NativeDatabase.opened(fresh));
    await freshDb.customSelect('SELECT 1').get();
    expect(describe(raw), describe(fresh));
    await freshDb.close();
    await db.close();
  });

  test(
    'an upgrade that is cut off changes nothing and can start over',
    () async {
      final folder = Directory.systemTemp.createTempSync('upgrade_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/qe_edu.sqlite');
      T inFile<T>(T Function(Database raw) use) {
        final raw = sqlite3.open(file.path);
        try {
          return use(raw);
        } finally {
          raw.dispose();
        }
      }

      final old = v10.DatabaseAtV10(NativeDatabase(file));
      await old.customSelect('SELECT 1').get();
      await old.close();
      inFile((raw) {
        raw.execute(
          "INSERT INTO app_meta (key, value) VALUES ('streak_best', '7')",
        );
        // Stops the upgrade at the last of its three new columns.
        raw.execute('ALTER TABLE attachments ADD COLUMN height INTEGER');
      });
      final before = inFile(describe);

      final cutOff = QeDatabase.forTesting(NativeDatabase(file));
      await expectLater(
        cutOff.customSelect('SELECT 1').get(),
        throwsA(anything),
      );
      await cutOff.close();
      expect(inFile((raw) => raw.userVersion), 10);
      expect(inFile(describe), before);

      inFile(
        (raw) => raw.execute('ALTER TABLE attachments DROP COLUMN height'),
      );
      final db = QeDatabase.forTesting(NativeDatabase(file));
      final streak = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('streak_best'))).getSingle();
      expect(streak.value, '7');
      await db.close();
      expect(inFile((raw) => raw.userVersion), db.schemaVersion);
    },
  );
}
