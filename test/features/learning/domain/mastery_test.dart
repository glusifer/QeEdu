import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

/// Stats, chapter list and chapter detail all count "mastered" by spec §13.9
/// (audit F-19): review ∧ interval ≥ 30 ∧ consecutive ≥ 4 ∧ ¬weak.
void main() {
  late QeDatabase db;

  setUp(() async {
    db = QeDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p',
            title: 'P',
            schemaVersion: 1,
            questionCount: 4,
            importedAt: 0,
            updatedAt: 0,
          ),
        );
    await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(
            id: const Value(1),
            packId: packId,
            name: 'T',
            sortOrder: 0,
          ),
        );
    final cases = [
      ('review', 30, 4, false), // mastered
      ('review', 30, 4, true), // weak → not mastered
      ('learning', 30, 4, false), // not in review → not mastered
      ('review', 29, 9, false), // interval too short
    ];
    for (var i = 0; i < cases.length; i++) {
      final (state, interval, cc, weak) = cases[i];
      await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              id: Value(i + 1),
              packId: packId,
              topicId: 1,
              questionUid: 'q$i',
              contentHash: 'h$i',
              qtype: 'single',
              stem: 's',
              optionsJson: jsonEncode(['a', 'b']),
              correctJson: jsonEncode([0]),
            ),
          );
      await db
          .into(db.reviewStates)
          .insert(
            ReviewStatesCompanion.insert(
              questionId: Value(i + 1),
              srsState: state,
              intervalDays: Value(interval),
              consecutiveCorrect: Value(cc),
              isWeak: Value(weak),
            ),
          );
    }
  });

  tearDown(() => db.close());

  test('Stats counts only spec-mastered cards', () async {
    final repo = StatsRepository(db, const SystemClock());
    expect(await repo.getMasteredCount(), 1);
  });

  test('chapter list and chapter detail agree with Stats', () async {
    final repo = LibraryRepository(db, const SystemClock());
    final chapters = await repo.watchChapterStats(1).first;
    expect(chapters.single.masteredQuestions, 1);
    final detail = await repo.getChapterDetailStats(1);
    expect(detail!.mastered, 1);
  });
}
