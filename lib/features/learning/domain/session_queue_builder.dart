import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class SessionQueueBuilder {
  final QeDatabase db;
  final SrsConfig config;

  const SessionQueueBuilder({required this.db, required this.config});

  Future<List<Question>> buildDailyQueue(DateTime now) async {
    await db.learningDao.ensureReviewStatesExist();
    final nowMs = now.millisecondsSinceEpoch;
    final endOfToday = logicalDayEnd(now);
    final startOfToday = logicalDayStart(now);

    final queue = <Question>[];

    // 1. Learning due
    final learning = await db.learningDao.getDueLearningCards(
      nowMs,
      config.sessionSize,
    );
    queue.addAll(learning);

    // 2. Review due
    if (queue.length < config.sessionSize) {
      final reviews = await db.learningDao.getDueReviewCards(
        endOfToday.millisecondsSinceEpoch,
        config.sessionSize - queue.length,
      );
      queue.addAll(reviews);
    }

    // 3. Weak injection
    final weakTarget = (config.sessionSize * (config.weakInjectionPct / 100))
        .floor();
    final existingIds = queue.map((q) => q.id).toList();
    final existingWeakCount = await db.learningDao.getWeakCountForIds(
      existingIds,
    );
    final neededWeak = weakTarget - existingWeakCount;

    if (neededWeak > 0 && queue.length < config.sessionSize) {
      final weakCards = await db.learningDao.getWeakPracticeCards(
        neededWeak,
        existingIds,
      );
      queue.addAll(weakCards.take(config.sessionSize - queue.length));
    }

    // 4. New intake
    final newSeenToday = await db.learningDao.getNewSeenToday(
      startOfToday.millisecondsSinceEpoch,
    );
    final remainingNew = config.dailyNewLimit - newSeenToday;

    if (queue.length < config.sessionSize) {
      if (remainingNew > 0) {
        final newCards = await db.learningDao.getNewCards(remainingNew);
        queue.addAll(newCards.take(config.sessionSize - queue.length));
      }
    }

    // 5. Extra practice fallback: If daily queue is still empty (e.g. daily goal met & no cards due),
    // pull extra practice cards so the user can practice as much as they want!
    if (queue.isEmpty) {
      final extraCards = await db.learningDao.getCustomPracticeCards(
        config.sessionSize,
        remainingNew,
        includeNew: false,
      );
      queue.addAll(extraCards);
    }

    // Truncate just in case
    if (queue.length > config.sessionSize) {
      queue.removeRange(config.sessionSize, queue.length);
    }

    // Interleave
    return interleave(queue);
  }

  Future<List<Question>> buildWeakQueue(int limit, {int? topicId}) async {
    final queue = await db.learningDao.getWeakPracticeCards(
      limit,
      [],
      topicId: topicId,
    );
    return interleave(queue);
  }

  Future<List<Question>> buildCustomQueue(
    int limit,
    DateTime now, {
    int? packId,
    int? topicId,
    bool includeNew = false,
  }) async {
    final startOfToday = logicalDayStart(now);
    final newSeenToday = await db.learningDao.getNewSeenToday(
      startOfToday.millisecondsSinceEpoch,
    );
    final remainingNew = config.dailyNewLimit - newSeenToday;

    final queue = await db.learningDao.getCustomPracticeCards(
      limit,
      remainingNew,
      packId: packId,
      topicId: topicId,
      includeNew: includeNew,
    );
    return interleave(queue);
  }

  /// Builds a queue from an explicit ordered list of question ids
  /// (e.g. practicing a starred collection). Suspended cards are excluded.
  Future<List<Question>> buildCollectionQueue(List<int> questionIds) async {
    if (questionIds.isEmpty) return [];
    final rows = await db.learningDao.getQuestionsByIds(questionIds);
    final byId = {for (final q in rows) q.id: q};
    return questionIds
        .map((id) => byId[id])
        .whereType<Question>()
        .toList(growable: false);
  }

  static List<Question> interleave(List<Question> queue) {
    if (queue.isEmpty) return queue;

    final result = List<Question>.from(queue);

    // 13.10.2: consecutive same-topic runs > 3 swapped with next different-topic item
    int runLength = 1;
    int currentTopic = result[0].topicId;

    for (int i = 1; i < result.length; i++) {
      if (result[i].topicId == currentTopic) {
        runLength++;
        if (runLength > 3) {
          // Find next different
          int swapIdx = -1;
          for (int j = i + 1; j < result.length; j++) {
            if (result[j].topicId != currentTopic) {
              swapIdx = j;
              break;
            }
          }
          if (swapIdx != -1) {
            final temp = result[i];
            result[i] = result[swapIdx];
            result[swapIdx] = temp;

            // We swapped in a different topic, so run is broken
            currentTopic = result[i].topicId;
            runLength = 1;
          } else {
            // No different topic available to break the run
          }
        }
      } else {
        currentTopic = result[i].topicId;
        runLength = 1;
      }
    }

    return result;
  }
}
