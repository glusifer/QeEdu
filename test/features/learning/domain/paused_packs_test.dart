import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

import '../../../support/study_db.dart';

class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;
  @override
  DateTime now() => _now;
}

/// Paused packs stay out of daily study, and packs take turns giving new cards
/// (docs/algorithm.md, 13.10).
void main() {
  late QeDatabase db;
  final now = DateTime(2026, 3, 10, 12);

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<List<int>> daily({int newLimit = 10, DateTime? at}) async {
    final queue = await SessionQueueBuilder(
      db: db,
      config: SrsConfig(dailyNewLimit: newLimit),
    ).buildDailyQueue(at ?? now);
    return [for (final q in queue) q.id];
  }

  ReviewStatesCompanion inState(String state, {bool weak = false}) =>
      ReviewStatesCompanion(
        srsState: Value(state),
        intervalDays: const Value(5),
        isWeak: Value(weak),
        lastReviewedAt: Value(dueFrom(now, -5)),
        dueAt: Value(dueFrom(now, state == 'fresh' ? 0 : -1)),
      );

  group('a paused pack', () {
    late int pack;

    /// Questions 1 to 4 are one of each kind the daily session takes.
    setUp(() async {
      pack = await seedPack(db, chapters: {'T': 4});
      await setReviewState(db, 1, inState('learning'));
      await setReviewState(db, 2, inState('review'));
      await setReviewState(db, 3, weakReview);
    });

    test('gives nothing to the daily session, and all of it again once it '
        'is back', () async {
      expect(await daily(), unorderedEquals([1, 2, 3, 4]));
      await db.packsDao.setPaused(pack, true);
      expect(await daily(), isEmpty);
      await db.packsDao.setPaused(pack, false);
      expect(await daily(), unorderedEquals([1, 2, 3, 4]));
    });

    test('leaves the other packs in the session', () async {
      await seedPack(db, uid: 'other', chapters: {'T': 1});
      await db.packsDao.setPaused(pack, true);
      expect(await daily(), [5]);
    });

    test('gives nothing to practice across all packs', () async {
      final builder = SessionQueueBuilder(db: db, config: const SrsConfig());
      await db.packsDao.setPaused(pack, true);
      expect(await builder.buildWeakQueue(10), isEmpty);
      expect(
        await builder.buildCustomQueue(10, now, includeNew: true),
        isEmpty,
      );
    });

    test('can still be practised by hand', () async {
      final builder = SessionQueueBuilder(db: db, config: const SrsConfig());
      await db.packsDao.setPaused(pack, true);
      expect(await builder.buildWeakQueue(10, packId: pack), hasLength(1));
      expect(await builder.buildWeakQueue(10, topicId: 1), hasLength(1));
      for (final (packId, topicId) in [(pack, null), (null, 1)]) {
        final queue = await builder.buildCustomQueue(
          10,
          now,
          packId: packId,
          topicId: topicId,
          includeNew: true,
        );
        expect(queue, hasLength(4));
      }
      expect(await builder.buildCollectionQueue([1, 4]), hasLength(2));
    });

    test('is not in the counts of Home and the reminder, nor in the '
        'forecast', () async {
      final dao = db.learningDao;
      final end = logicalDayEnd(now).millisecondsSinceEpoch;
      Future<List<int>> counts() async => [
        await dao.getDueCount(end),
        await dao.getNewLeftToday(10, 0),
        await dao.getWeakCount(),
        (await StatsRepository(
          db,
          _FixedClock(now),
        ).getDueForecast(1)).single.dueCount,
      ];
      expect(await counts(), [2, 1, 1, 2]);
      await db.packsDao.setPaused(pack, true);
      expect(await counts(), [0, 0, 0, 0]);
    });

    test('is not offered to go on with', () async {
      expect(await db.packsDao.getPacksToContinue(3), hasLength(1));
      await db.packsDao.setPaused(pack, true);
      expect(await db.packsDao.getPacksToContinue(3), isEmpty);
    });

    test('does not keep the day open (§13.12.1)', () async {
      final key = dateKey(now);
      final nowMs = now.millisecondsSinceEpoch;
      await db
          .into(db.dailyStats)
          .insert(
            DailyStatsCompanion.insert(
              dateKey: key,
              reviewsDone: const Value(1),
            ),
          );
      final streak = StreakEngine(db: db, config: const SrsConfig());
      expect(await streak.evaluateGoalAfterReview(key, nowMs), isFalse);
      await db.packsDao.setPaused(pack, true);
      expect(await streak.evaluateGoalAfterReview(key, nowMs), isTrue);
    });
  });

  group('new cards', () {
    /// Answers today's new cards, and returns their packs.
    Future<List<int>> studyNew(int limit, DateTime at) async {
      final cards = await db.learningDao.getNewCards(limit);
      for (final (i, card) in cards.indexed) {
        await logAnswer(
          db,
          card.id,
          at.add(Duration(minutes: i)),
          wasNew: true,
        );
        await setReviewState(db, card.id, weakReview);
      }
      return [for (final card in cards) card.packId];
    }

    test('come from the packs in turn', () async {
      await seedPack(db, uid: 'a', chapters: {'T': 100});
      await seedPack(db, uid: 'b', chapters: {'T': 100});
      expect(await daily(newLimit: 4), [1, 101, 2, 102]);
    });

    test('reach every pack over the days, also with a limit below the '
        'number of packs', () async {
      for (final uid in ['a', 'b', 'c', 'd', 'e']) {
        await seedPack(db, uid: uid, chapters: {'T': 20});
      }
      expect(await studyNew(3, now), [1, 2, 3]);
      expect(await studyNew(3, now.add(const Duration(days: 1))), [4, 5, 1]);
      expect(await studyNew(3, now.add(const Duration(days: 2))), [2, 3, 4]);
    });

    test('keep the turn within a day that is studied in parts', () async {
      await seedPack(db, uid: 'a', chapters: {'T': 9});
      await seedPack(db, uid: 'b', chapters: {'T': 9});
      expect(await studyNew(1, now), [1]);
      expect(await studyNew(1, now.add(const Duration(hours: 1))), [2]);
      expect(await studyNew(1, now.add(const Duration(hours: 2))), [1]);
    });

    test('added by hand come first, unless their pack is paused', () async {
      final a = await seedPack(db, uid: 'a', chapters: {'T': 2});
      await seedPack(db, uid: 'b', chapters: {'T': 2});
      await (db.update(db.questions)..where((q) => q.id.equals(4))).write(
        const QuestionsCompanion(questionUid: Value('${ownUidPrefix}1')),
      );
      Future<List<int>> ids() async => [
        for (final q in await db.learningDao.getNewCards(9)) q.id,
      ];
      expect(await ids(), [4, 1, 3, 2]);
      await db.packsDao.setPaused(a, true);
      expect(await ids(), [4, 3]);
      await db.packsDao.setPaused(a, false);
      await db.packsDao.setPaused(2, true);
      expect(await ids(), [1, 2]);
    });
  });
}
