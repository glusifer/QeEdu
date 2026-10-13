import 'dart:math';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

class TestClock implements Clock {
  final DateTime _now;
  const TestClock(this._now);

  @override
  DateTime now() => _now;
}

void main() {
  late QeDatabase db;
  late StatsRepository repo;
  final clock = TestClock(DateTime(2026, 1, 1));

  // setUpAll, not setUp: the corpus is read-only for every test below, so
  // seeding it per-test tripled a 200k-row insert (600k rows) and made the
  // default `flutter test` lane appear to hang.
  setUpAll(() async {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    repo = StatsRepository(db, clock);

    // Seed data: 1 pack, 10 topics, 1000 questions, 200,000 review logs
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p1',
            title: 'Pack',
            schemaVersion: 1,
            questionCount: 1000,
            importedAt: 0,
            updatedAt: 0,
          ),
        );

    final topicIds = <int>[];
    for (int i = 0; i < 10; i++) {
      topicIds.add(
        await db
            .into(db.topics)
            .insert(
              TopicsCompanion.insert(
                packId: packId,
                name: 'Topic $i',
                sortOrder: i,
              ),
            ),
      );
    }

    final rand = Random(42);
    final questions = <QuestionsCompanion>[];
    for (int i = 0; i < 1000; i++) {
      questions.add(
        QuestionsCompanion.insert(
          id: Value(i + 1),
          packId: packId,
          topicId: topicIds[i % 10],
          questionUid: 'q$i',
          contentHash: 'hash',
          qtype: 'single',
          stem: 'stem',
          optionsJson: '[]',
          correctJson: '[]',
          difficulty: const Value(1),
          isActive: const Value(true),
        ),
      );
    }
    await db.batch((b) => b.insertAll(db.questions, questions));

    final logs = <ReviewLogCompanion>[];
    final nowMs = clock.now().millisecondsSinceEpoch;
    for (int i = 0; i < 200000; i++) {
      final qId = rand.nextInt(1000) + 1;
      final daysAgo = rand.nextInt(180);
      final reviewedAt = nowMs - (daysAgo * 86400000);

      logs.add(
        ReviewLogCompanion.insert(
          wasNew: false,
          questionId: qId,
          sessionId: 1, // dummy
          reviewedAt: reviewedAt,
          wasCorrect: rand.nextBool(),
          responseMs: 5000,
          grade: 'good',
          reviewKind: 'scheduled',
          intervalBefore: Value(rand.nextInt(40)),
          intervalAfter: Value(rand.nextInt(45)),
          easeBefore: const Value(2.5),
          easeAfter: const Value(2.5),
        ),
      );
    }

    // insert in batches
    for (int i = 0; i < 200000; i += 10000) {
      await db.batch(
        (b) => b.insertAll(db.reviewLog, logs.sublist(i, i + 10000)),
      );
    }
  });

  tearDownAll(() async {
    await db.close();
  });

  test('Performance: ST-3 Retention (200k logs) < 1000ms', () async {
    final sw = Stopwatch()..start();
    await repo.getRetention(30);
    sw.stop();
    expect(sw.elapsedMilliseconds, lessThan(1000));
  }, tags: ['perf']);

  test('Performance: ST-10 Topic Accuracy (200k logs) < 1000ms', () async {
    final sw = Stopwatch()..start();
    await repo.getTopicAccuracy();
    sw.stop();
    expect(sw.elapsedMilliseconds, lessThan(1000));
  }, tags: ['perf']);

  test('Performance: ST-11 Learning Velocity (200k logs) < 1000ms', () async {
    final sw = Stopwatch()..start();
    await repo.getLearningVelocity(12);
    sw.stop();
    expect(sw.elapsedMilliseconds, lessThan(1000));
  }, tags: ['perf']);
}
