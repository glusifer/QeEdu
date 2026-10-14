import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/stats/presentation/widgets/activity_chart.dart';

void main() {
  test('activity date labels never sit on neighbouring bars', () {
    for (final count in [1, 7, 13, 14, 15]) {
      final shown = [
        for (var i = 0; i < count; i++)
          if (showActivityDateLabel(i, count)) i,
      ];
      expect(shown.last, count - 1, reason: 'today is labelled ($count)');
      for (var k = 1; k < shown.length; k++) {
        expect(shown[k] - shown[k - 1], greaterThanOrEqualTo(3));
      }
    }
  });
}
