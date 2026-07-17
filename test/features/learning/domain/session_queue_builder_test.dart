import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';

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
}
