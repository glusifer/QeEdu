import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

import '../../../support/study_db.dart';

void main() {
  group('SessionQueueBuilder interleaving', () {
    test('interleave breaks runs of same topic > 3', () {
      // We only care about topicId for interleaving
      Question mockQ(int id, int topicId) {
        return Question(
          id: id,
          packId: 1,
          topicId: topicId,
          questionUid: 'uid$id',
          contentHash: 'hash',
          qtype: 'single',
          stem: 'q',
          optionsJson: '[]',
          correctJson: '[]',
          explanation: '',
          reference: '',
          subtopic: '',
          difficulty: 1,
          tags: '',
          mediaJson: '[]',
          isActive: true,
        );
      }

      final input = [
        mockQ(1, 1),
        mockQ(2, 1),
        mockQ(3, 1),
        mockQ(4, 1), // This makes run length 4, should swap
        mockQ(5, 2), // Should swap with 4
        mockQ(6, 1),
      ];

      final result = SessionQueueBuilder.interleave(input);

      expect(result[0].id, 1);
      expect(result[1].id, 2);
      expect(result[2].id, 3);
      expect(result[3].id, 5); // Swapped
      expect(result[4].id, 4); // Swapped
      expect(result[5].id, 6);
    });
  });

  group('practice queues', () {
    late QeDatabase db;
    late SessionQueueBuilder builder;
    final now = DateTime(2026, 3, 10, 12);

    setUp(() {
      db = memoryDb();
      builder = SessionQueueBuilder(db: db, config: const SrsConfig());
    });
    tearDown(() => db.close());

    ReviewStatesCompanion seen({required int daysAgo, required int dueIn}) =>
        ReviewStatesCompanion(
          srsState: const Value('review'),
          intervalDays: Value(daysAgo + dueIn),
          lastReviewedAt: Value(dueFrom(now, -daysAgo)),
          dueAt: Value(dueFrom(now, dueIn)),
        );

    test('serve due, then weak, then the longest unseen (C-12)', () async {
      await seedPack(db, chapters: {'T': 5});
      await setReviewState(db, 1, seen(daysAgo: 1, dueIn: 9));
      await setReviewState(db, 2, seen(daysAgo: 8, dueIn: 9));
      await setReviewState(
        db,
        3,
        seen(daysAgo: 2, dueIn: 9).copyWith(isWeak: const Value(true)),
      );
      await setReviewState(db, 4, seen(daysAgo: 3, dueIn: 0));

      Future<List<int>> queue({required int limit, bool withNew = false}) =>
          builder
              .buildCustomQueue(limit, now, includeNew: withNew)
              .then((q) => [for (final question in q) question.id]);

      expect(await queue(limit: 10), [4, 3, 2, 1]);
      expect(await queue(limit: 3), [4, 3, 2]);
      expect(await queue(limit: 10, withNew: true), [4, 3, 2, 1, 5]);
    });

    test('weak practice stays inside its chapter and pack (C-11)', () async {
      final weak = seen(
        daysAgo: 1,
        dueIn: 1,
      ).copyWith(isWeak: const Value(true));
      final first = await seedPack(db, chapters: {'A': 1, 'B': 1}, state: weak);
      await seedPack(db, uid: 'other', chapters: {'A': 1}, state: weak);

      expect(await builder.buildWeakQueue(10), hasLength(3));
      expect(
        (await builder.buildWeakQueue(10, packId: first)).map((q) => q.id),
        unorderedEquals([1, 2]),
      );
      expect((await builder.buildWeakQueue(10, topicId: 2)).single.id, 2);
    });

    test('the daily queue takes overdue cards before weak ones '
        '(§13.10.1)', () async {
      await seedPack(db, chapters: {'T': 3});
      await setReviewState(db, 1, seen(daysAgo: 9, dueIn: 0));
      await setReviewState(
        db,
        2,
        seen(daysAgo: 9, dueIn: 0).copyWith(isWeak: const Value(true)),
      );
      await setReviewState(db, 3, seen(daysAgo: 40, dueIn: -30));

      final due = await db.learningDao.getDueReviewCards(dueFrom(now, 1), 10);
      expect([for (final q in due) q.id], [3, 2, 1]);
    });
  });
}
