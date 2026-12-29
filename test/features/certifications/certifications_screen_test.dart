import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/certifications/data/certifications_repository.dart';
import 'package:qe_edu/features/certifications/presentation/certifications_screen.dart';
import 'package:qe_edu/features/home/presentation/home_screen.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

class _Clock implements Clock {
  @override
  DateTime now() => DateTime(2026, 3, 10, 20);
}

/// Exams as the learner sees them (audit O-11, C-22).
void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<int> addExam(DateTime date) => CertificationsRepository(
    db,
    _Clock(),
  ).createCertification(name: 'ISTQB', examDate: date);

  testWidgets('an existing exam can lose its date', (tester) async {
    await tester.runAsync(() => addExam(DateTime(2026, 3, 11)));
    await pumpOnPhone(
      tester,
      const CertificationsScreen(),
      overrides: [
        dbProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(_Clock()),
      ],
    );
    await settleDb(tester);
    expect(find.text('1 day to exam'), findsOneWidget);
    // Screen readers read the name of the + button.
    expect(find.byTooltip('New Certification'), findsOneWidget);

    await tester.tap(find.text('ISTQB'));
    await settleDb(tester);
    await tester.tap(find.byTooltip('Remove exam date'));
    await settleDb(tester);
    expect(find.text('No exam date'), findsOneWidget);
    expect(find.text('No exam date set'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('deleting an exam asks first', (tester) async {
    await tester.runAsync(() => addExam(DateTime(2026, 3, 11)));
    await pumpOnPhone(
      tester,
      const CertificationsScreen(),
      overrides: [
        dbProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(_Clock()),
      ],
    );
    await settleDb(tester);
    await tester.tap(find.text('ISTQB'));
    await settleDb(tester);
    for (final (answer, left) in [('Cancel', 1), ('Delete', 0)]) {
      await tester.tap(find.byTooltip('Delete'));
      await settleDb(tester);
      expect(find.text('Delete “ISTQB”?'), findsOneWidget);
      await tester.tap(find.text(answer));
      await settleDb(tester);
      final exams = await tester.runAsync(
        () => db.select(db.certifications).get(),
      );
      expect(exams, hasLength(left));
    }
    await closeApp(tester);
  });

  testWidgets('Home follows the exam without a restart, exam day included', (
    tester,
  ) async {
    await tester.runAsync(() => seedPack(db));
    await pumpWholeApp(tester, db);
    expect(find.byType(HomeScreen), findsOneWidget);
    final now = DateTime.now();
    await tester.runAsync(
      () => addExam(DateTime(now.year, now.month, now.day)),
    );
    await settleDb(tester);
    expect(find.textContaining('ISTQB', findRichText: true), findsOneWidget);
    await closeApp(tester);
  });
}
