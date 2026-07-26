import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/logging/qe_log.dart';
import 'package:qe_edu/core/presentation/fatal_error_screen.dart';

void main() {
  setUp(() {
    QeLog.clear();
  });

  test('QeLog ring rotation caps at 200 entries', () {
    for (int i = 0; i < 250; i++) {
      QeLog.info('Log entry $i');
    }

    expect(QeLog.logs.length, equals(200));
    expect(QeLog.logs.first.message, equals('Log entry 50'));
    expect(QeLog.logs.last.message, equals('Log entry 249'));
  });

  testWidgets('FatalErrorScreen renders given an error', (tester) async {
    QeLog.error('Bootstrap DB crash', 'DB locked');

    await tester.pumpWidget(
      const FatalErrorScreen(
        error: 'DatabaseException: DB locked',
      ),
    );

    expect(find.text('qeEdu failed to start'), findsOneWidget);
    expect(find.text('Error: DatabaseException: DB locked'), findsOneWidget);
    expect(find.text('Copy Details'), findsOneWidget);
  });
}
