import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

import '../../../support/study_db.dart';

/// Chapter numbers count questions, not answers (audit C-02).
void main() {
  late QeDatabase db;
  late LibraryRepository repo;
  final yesterday = DateTime.now().subtract(const Duration(days: 1));

  setUp(() async {
    db = memoryDb();
    repo = LibraryRepository(db, const SystemClock());
    await seedPack(db, chapters: {'A': 3, 'B': 1});
    await setReviewState(
      db,
      1,
      ReviewStatesCompanion(
        srsState: const Value('review'),
        isWeak: const Value(true),
        dueAt: Value(yesterday.millisecondsSinceEpoch),
      ),
    );
    await setReviewState(
      db,
      2,
      const ReviewStatesCompanion(
        srsState: Value('review'),
        intervalDays: Value(60),
        consecutiveCorrect: Value(5),
        dueAt: Value(8640000000000000),
      ),
    );
    for (final correct in [true, false, false, true, true]) {
      await logAnswer(db, 1, yesterday, correct: correct);
    }
    await logAnswer(db, 4, yesterday);
  });

  tearDown(() => db.close());

  test('five answers to one question are still one question', () async {
    final chapters = await repo.watchChapterStats(1).first;
    expect(
      [
        for (final c in chapters)
          (
            c.topic.name,
            c.totalQuestions,
            c.weakQuestions,
            c.masteredQuestions,
          ),
      ],
      [('A', 3, 1, 1), ('B', 1, 0, 0)],
    );

    final a = (await repo.getChapterDetailStats(1))!;
    expect((a.totalQuestions, a.due, a.weak, a.mastered), (3, 1, 1, 1));
    expect(a.accuracy, 60);
    expect((await repo.getChapterDetailStats(2))!.accuracy, 100);
    expect(await repo.getChapterDetailStats(9), isNull);
  });

  test('a new answer updates an open chapter', () async {
    final accuracy = repo.watchChapterDetailStats(1).map((c) => c!.accuracy);
    final seen = expectLater(accuracy, emitsInOrder([60.0, 50.0]));
    await pumpEventQueue();
    await logAnswer(db, 1, DateTime.now(), correct: false);
    await seen;
  });

  test('questions a pack update removed do not count', () async {
    await db
        .update(db.questions)
        .write(const QuestionsCompanion(isActive: Value(false)));
    expect(await repo.watchChapterStats(1).first, isEmpty);
    final a = (await repo.getChapterDetailStats(1))!;
    expect((a.totalQuestions, a.due, a.accuracy), (0, 0, null));
  });
}
