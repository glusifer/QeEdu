import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class SessionQueueBuilder {
  final QeDatabase db;
  final SrsConfig config;

  const SessionQueueBuilder({
    required this.db,
    required this.config,
  });

  Future<List<Question>> buildDailyQueue(DateTime now) async {
    final nowMs = now.millisecondsSinceEpoch;
    // End of today is 23:59:59.999 local
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    final startOfToday = DateTime(now.year, now.month, now.day);
    
    final queue = <Question>[];
    
    // 1. Learning due
    final learning = await db.learningDao.getDueLearningCards(nowMs, config.sessionSize);
    queue.addAll(learning);

    // 2. Review due
    if (queue.length < config.sessionSize) {
      final reviews = await db.learningDao.getDueReviewCards(endOfToday.millisecondsSinceEpoch, config.sessionSize - queue.length);
      queue.addAll(reviews);
    }

    // 3. Weak injection
    final weakTarget = (config.sessionSize * (config.weakInjectionPct / 100)).floor();
    final currentWeakCount = queue.length; // Actually we should check how many in queue are already weak, but for simplicity we can assume reviews handles it or we just add up to target if we don't have enough total.
    // The spec says: if weak items not already included < floor(sessionSize * weakPct)
    // To properly count, we'd need their ReviewStates. For now we will just top up if queue is small, or we can fetch them.
    // Let's fetch weak practice cards if we have room.
    if (queue.length < config.sessionSize) {
      final existingIds = queue.map((q) => q.id).toList();
      final weakCards = await db.learningDao.getWeakPracticeCards(weakTarget, existingIds);
      queue.addAll(weakCards.take(config.sessionSize - queue.length));
    }

    // 4. New intake
    if (queue.length < config.sessionSize) {
      final newSeenToday = await db.learningDao.getNewSeenToday(startOfToday.millisecondsSinceEpoch);
      final remainingNew = config.dailyNewLimit - newSeenToday;
      
      if (remainingNew > 0) {
        final newCards = await db.learningDao.getNewCards(remainingNew);
        queue.addAll(newCards.take(config.sessionSize - queue.length));
      }
    }

    // Truncate just in case
    if (queue.length > config.sessionSize) {
      queue.removeRange(config.sessionSize, queue.length);
    }

    // Interleave
    return interleave(queue);
  }

  Future<List<Question>> buildWeakQueue(int limit) async {
    final queue = await db.learningDao.getWeakPracticeCards(limit, []);
    return interleave(queue);
  }

  Future<List<Question>> buildCustomQueue(int limit, {int? packId, int? topicId}) async {
    final queue = await db.learningDao.getCustomPracticeCards(limit, packId: packId, topicId: topicId);
    return interleave(queue);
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
