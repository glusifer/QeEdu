import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/weakness.dart';

void main() {
  group('WeaknessDetector', () {
    const config = SrsConfig();
    const detector = WeaknessDetector(config);

    test('isWeak is true if lapses >= threshold', () {
      const state = ReviewSnapshot(srsState: SrsState.learning, lapses: 3);
      expect(detector.isWeak(currentState: state, recentAccuracy: []), isTrue);
    });

    test('isWeak is true if accuracy < threshold within window', () {
      const state = ReviewSnapshot(srsState: SrsState.review, lapses: 0);
      // 5 reviews: 2 correct, 3 incorrect => 40% accuracy
      final recent = [true, false, false, true, false];
      expect(
        detector.isWeak(currentState: state, recentAccuracy: recent),
        isTrue,
      );
    });

    test('isWeak is false if accuracy >= threshold within window', () {
      const state = ReviewSnapshot(srsState: SrsState.review, lapses: 0);
      // 5 reviews: 3 correct, 2 incorrect => 60% accuracy
      final recent = [true, false, true, true, false];
      expect(
        detector.isWeak(currentState: state, recentAccuracy: recent),
        isFalse,
      );
    });

    test(
      'isMastered requires review state, min interval, and min consecutive correct',
      () {
        // Not review state
        expect(
          detector.isMastered(
            currentState: const ReviewSnapshot(
              srsState: SrsState.learning,
              intervalDays: 40,
              consecutiveCorrect: 10,
            ),
          ),
          isFalse,
        );

        // Interval too low
        expect(
          detector.isMastered(
            currentState: const ReviewSnapshot(
              srsState: SrsState.review,
              intervalDays: 20,
              consecutiveCorrect: 10,
            ),
          ),
          isFalse,
        );

        // Consecutive too low
        expect(
          detector.isMastered(
            currentState: const ReviewSnapshot(
              srsState: SrsState.review,
              intervalDays: 40,
              consecutiveCorrect: 2,
            ),
          ),
          isFalse,
        );

        // Valid
        expect(
          detector.isMastered(
            currentState: const ReviewSnapshot(
              srsState: SrsState.review,
              intervalDays: 30,
              consecutiveCorrect: 4,
            ),
          ),
          isTrue,
        );
      },
    );
  });
}
