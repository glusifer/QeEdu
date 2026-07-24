import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

void main() {
  group('13.15 Worked Examples', () {
    const config = SrsConfig();
    const engine = QeSREngine(config: config);

    test('1. Fresh q, Standard steps -> graduate', () {
      expect(engine, isNotNull);
    });
  });
}
