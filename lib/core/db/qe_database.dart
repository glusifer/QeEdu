import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'daos/learning_dao.dart';
import 'daos/packs_dao.dart';
import 'daos/questions_dao.dart';
import 'history_repair.dart';
import 'tables.dart';

part 'qe_database.g.dart';

@DriftDatabase(
  tables: [
    Packs,
    Topics,
    Questions,
    ReviewStates,
    Sessions,
    ReviewLog,
    DailyStats,
    Achievements,
    AppMeta,
    ImportBatches,
    StagedQuestions,
    Attachments,
    QuestionRevisions,
    QuestionNotes,
    Collections,
    CollectionItems,
    Certifications,
    CertificationPacks,
  ],
  daos: [PacksDao, QuestionsDao, LearningDao],
)
class QeDatabase extends _$QeDatabase {
  QeDatabase() : super(_openConnection());
  QeDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await _createFtsObjects(m);
        await _createNotesFtsObjects(m);
        await _createStagedRowIndex();
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_staged_questions_batch_hash ON staged_questions(batch_id, content_hash);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_review_log_reviewed_at ON review_log(reviewed_at);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_review_log_question_id ON review_log(question_id);',
        );
        await _createParentIndexes();
      },
      // All or nothing: a phone that switches off halfway would otherwise leave
      // a database that no later start can upgrade. The version belongs to it.
      onUpgrade: (m, from, to) => transaction(() async {
        if (from < 2) {
          // Schema v2: M22 FTS5 migration
          await _createFtsObjects(m);

          // Backfill existing questions into the FTS table
          await customStatement('''
            INSERT INTO question_fts(rowid, stem, options_json, explanation, tags)
            SELECT id, stem, options_json, explanation, tags FROM questions;
          ''');
        }
        if (from < 3) {
          // Schema v3: Add ON DELETE CASCADE to review_states.question_id
          // ignore: experimental_member_use
          await m.alterTable(TableMigration(reviewStates));
        }
        if (from < 4) {
          // Schema v4: Phase 8.5 M31 Add overview/chapter fields
          await m.addColumn(packs, packs.overview);
          await m.addColumn(topics, topics.summary);
          await m.addColumn(topics, topics.keyPoints);
          await m.addColumn(topics, topics.whyEssential);
          await m.addColumn(topics, topics.introSeen);
        }
        if (from < 5) {
          // Schema v5: Phase 4 IMP-1 Import Pipeline v2 staging schema
          await m.createTable(importBatches);
          await m.createTable(stagedQuestions);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_staged_questions_batch_id ON staged_questions(batch_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_staged_questions_batch_hash ON staged_questions(batch_id, content_hash);',
          );
        }
        if (from < 6) {
          // Schema v6: IMP-6 dormant schema for media, revisions, sync
          await m.createTable(attachments);
          await m.createTable(questionRevisions);
          await m.addColumn(packs, packs.deletedAt);
          await m.addColumn(topics, topics.updatedAt);
          await m.addColumn(topics, topics.deletedAt);
          await m.addColumn(questions, questions.updatedAt);
          await m.addColumn(questions, questions.deletedAt);
        }
        if (from < 7) {
          // Schema v7: Phase 5.2 Performance Hardening M11
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_review_log_reviewed_at ON review_log(reviewed_at);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_review_log_question_id ON review_log(question_id);',
          );
        }
        if (from < 8) {
          // Schema v8: Question notes
          await m.createTable(questionNotes);
          await _createNotesFtsObjects(m);
        }
        if (from < 9) {
          // Schema v9: Phase 6.3 Collections + Phase 6.5 Certification profiles
          await m.createTable(collections);
          await m.createTable(collectionItems);
          await m.createTable(certifications);
          await m.createTable(certificationPacks);
        }
        if (from < 10) {
          // Schema v10: the star button's collection is marked, not found by
          // its name; a resumed session knows it was a single run.
          await m.addColumn(sessions, sessions.singleRun);
          if (from == 9) {
            // Before v9 the table was created just above, complete.
            await m.addColumn(collections, collections.isSystem);
            await customStatement(
              'UPDATE collections SET is_system = 1 WHERE id = '
              "(SELECT MIN(id) FROM collections WHERE name = 'Starred')",
            );
          }
          await _createParentIndexes();
        }
        if (from >= 6 && from < 11) {
          // Schema v11: where a picture is shown, and its size. Before v6 the
          // table was created just above, complete.
          await m.addColumn(attachments, attachments.place);
          await m.addColumn(attachments, attachments.width);
          await m.addColumn(attachments, attachments.height);
        }
        if (from >= 5 && from < 10) {
          // Every import used to leave a second copy of its pack behind.
          await customStatement('DELETE FROM staged_questions');
        }
        if (from < 12) {
          // Schema v12: the new index does the old one's work too.
          await customStatement(
            'DROP INDEX IF EXISTS idx_staged_questions_batch_id',
          );
          await _createStagedRowIndex();
        }
        if (from < 13) {
          // Schema v13: packs left out of daily study.
          await m.addColumn(packs, packs.isPaused);
        }
        await customStatement('PRAGMA user_version = $to');
      }),
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON;');
        await customStatement('PRAGMA journal_mode=WAL;');

        if (details.hadUpgrade) await compact();

        // Auto-heal guard: only run auto-heal if orphaned question rows exist
        final orphanCheck = await customSelect(
          'SELECT COUNT(*) as count FROM questions WHERE id NOT IN (SELECT question_id FROM review_states)',
        ).getSingle();
        final orphanCount = orphanCheck.read<int>('count');
        if (orphanCount > 0) {
          await customStatement('''
            INSERT INTO review_states (question_id, srs_state)
            SELECT id, 'fresh' FROM questions 
            WHERE id NOT IN (SELECT question_id FROM review_states)
          ''');
          debugPrint(
            '[Database] Auto-healed $orphanCount missing review_states',
          );
        }

        try {
          await repairHistoryOnce(this);
        } catch (e) {
          // Wrong counts are no reason to keep the app from opening.
          debugPrint('[Database] History repair failed: $e');
        }
      },
    );
  }

  /// Gives the space of deleted rows back to the phone once it is worth
  /// rewriting the file. SQLite on its own only keeps it for later rows.
  Future<void> compact() async {
    Future<int> pragma(String name) async =>
        (await customSelect('PRAGMA $name').getSingle()).data.values.single
            as int;
    final free = await pragma('freelist_count') * await pragma('page_size');
    if (free < compactFrom) return;
    try {
      await customStatement('VACUUM');
    } catch (e) {
      // Needs as much free space again as the data takes. Without it the
      // file just stays larger.
      debugPrint('[Database] Compacting failed: $e');
    }
  }

  /// The unused space, in bytes, that [compact] acts on.
  static const compactFrom = 4 * 1024 * 1024;

  /// An import reads its rows page by page in the order of the file. Without
  /// this, every page sorts all the rows that are left.
  Future<void> _createStagedRowIndex() => customStatement(
    'CREATE INDEX IF NOT EXISTS idx_staged_questions_batch_row '
    'ON staged_questions(batch_id, row_no)',
  );

  /// Without these, opening a pack or a chapter reads every question, and
  /// deleting a question reads every row that could point at it.
  Future<void> _createParentIndexes() async {
    for (final (table, column) in const [
      ('questions', 'pack_id'),
      ('questions', 'topic_id'),
      ('review_log', 'session_id'),
      ('collection_items', 'question_id'),
      ('attachments', 'question_id'),
      ('question_revisions', 'question_id'),
    ]) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_${table}_$column ON $table($column);',
      );
    }
  }

  Future<void> _createFtsObjects(Migrator m) async {
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS question_fts USING fts5(
        stem,
        options_json,
        explanation,
        tags,
        content=questions,
        content_rowid=id,
        tokenize='unicode61 remove_diacritics 2'
      );
    ''');

    // Create triggers (use IF NOT EXISTS in case drift already made them)
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS questions_ai AFTER INSERT ON questions BEGIN
        INSERT INTO question_fts(rowid, stem, options_json, explanation, tags)
        VALUES (new.id, new.stem, new.options_json, new.explanation, new.tags);
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS questions_ad AFTER DELETE ON questions BEGIN
        INSERT INTO question_fts(question_fts, rowid, stem, options_json, explanation, tags)
        VALUES ('delete', old.id, old.stem, old.options_json, old.explanation, old.tags);
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS questions_au AFTER UPDATE ON questions BEGIN
        INSERT INTO question_fts(question_fts, rowid, stem, options_json, explanation, tags)
        VALUES ('delete', old.id, old.stem, old.options_json, old.explanation, old.tags);
        INSERT INTO question_fts(rowid, stem, options_json, explanation, tags)
        VALUES (new.id, new.stem, new.options_json, new.explanation, new.tags);
      END;
    ''');
  }

  Future<void> _createNotesFtsObjects(Migrator m) async {
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS question_notes_fts USING fts5(
        body,
        content=question_notes,
        content_rowid=question_id,
        tokenize='unicode61 remove_diacritics 2'
      );
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS question_notes_ai AFTER INSERT ON question_notes BEGIN
        INSERT INTO question_notes_fts(rowid, body)
        VALUES (new.question_id, new.body);
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS question_notes_ad AFTER DELETE ON question_notes BEGIN
        INSERT INTO question_notes_fts(question_notes_fts, rowid, body)
        VALUES ('delete', old.question_id, old.body);
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS question_notes_au AFTER UPDATE ON question_notes BEGIN
        INSERT INTO question_notes_fts(question_notes_fts, rowid, body)
        VALUES ('delete', old.question_id, old.body);
        INSERT INTO question_notes_fts(rowid, body)
        VALUES (new.question_id, new.body);
      END;
    ''');
  }
}

final dbProvider = Provider<QeDatabase>((ref) {
  final db = QeDatabase();
  ref.onDispose(db.close);
  return db;
});

/// The database file in the app documents folder.
const qeDatabaseFileName = 'qe_edu.sqlite';

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, qeDatabaseFileName));

    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }

    final cachebase = (await getTemporaryDirectory()).path;
    sqlite3.tempDirectory = cachebase;

    return NativeDatabase.createInBackground(file);
  });
}
