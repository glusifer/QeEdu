import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/home/presentation/widgets/study_packs.dart';
import 'package:qe_edu/features/learning/presentation/session_screen.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

/// Refuses to save a switch, as a full phone would.
class _FullPhone extends LibraryRepository {
  _FullPhone(QeDatabase db) : super(db, const SystemClock());

  @override
  Future<void> setPaused(int packId, bool paused) =>
      throw Exception('database or disk is full');
}

/// Choosing the packs to study, from Home.
void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<bool> isPaused(WidgetTester tester, int id) async =>
      (await tester.runAsync(
        db.select(db.packs).get,
      ))!.singleWhere((p) => p.id == id).isPaused;

  testWidgets('one pack needs no choice', (tester) async {
    await tester.runAsync(() => seedPack(db));
    await pumpWholeApp(tester, db);
    expect(find.text('Packs you study'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a switch pauses a pack at once, and Home and the Library '
      'show it', (tester) async {
    await tester.runAsync(() => seedPack(db, uid: 'a', chapters: {'T': 3}));
    await tester.runAsync(() => seedPack(db, uid: 'b', chapters: {'T': 4}));
    await pumpWholeApp(tester, db);
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('7'), findsOneWidget); // New

    await tester.tap(find.text('Packs you study'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'b'));
    await settleDb(tester);
    expect(await isPaused(tester, 2), isTrue);
    expect(find.text('Paused'), findsOneWidget);

    await tester.tapAt(const Offset(200, 20)); // Outside the sheet.
    await tester.pumpAndSettle();
    await settleDb(tester);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await settleDb(tester);
    Finder paused(String title) => find.descendant(
      of: find.widgetWithText(PackCard, title),
      matching: find.text('Paused'),
    );
    expect(paused('a'), findsNothing);
    expect(paused('b'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('with every pack paused, Home offers the switches instead of '
      'an empty session', (tester) async {
    await tester.runAsync(() => seedPack(db));
    await tester.runAsync(() => db.packsDao.setPaused(1, true));
    await pumpWholeApp(tester, db);
    expect(find.text('All packs are paused'), findsOneWidget);
    expect(find.byType(StudyPacksLine), findsOneWidget);
    expect(find.text('Packs you study'), findsNothing);

    await tester.tap(find.text('Choose packs'));
    await tester.pumpAndSettle();
    expect(find.byType(SessionScreen), findsNothing);
    await tester.tap(find.byType(SwitchListTile));
    await settleDb(tester);
    expect(await isPaused(tester, 1), isFalse);
    expect(find.text('All packs are paused'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a switch that cannot be saved stays where it was and says '
      'so', (tester) async {
    await tester.runAsync(() => seedPack(db));
    await pumpOnPhone(
      tester,
      const Scaffold(body: StudyPacksSheet()),
      overrides: [libraryRepositoryProvider.overrideWithValue(_FullPhone(db))],
    );
    await settleDb(tester);
    await tester.tap(find.byType(SwitchListTile));
    await settleDb(tester);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isTrue);
    expect(find.textContaining('couldn’t be saved'), findsOneWidget);
    await closeApp(tester);
  });

  for (final (name, size, scale, locale) in const [
    ('200 % text', Size(360, 780), 2.0, Locale('de')),
    ('a phone held sideways', Size(780, 360), 1.0, Locale('en')),
    ('Arabic with 200 % text', Size(360, 780), 2.0, Locale('ar')),
  ]) {
    testWidgets('the line and the sheet fit: $name', (tester) async {
      const title = 'API 510 Pressure Vessel Inspector, body of knowledge';
      final packs = await tester.runAsync(() async {
        for (final uid in [title, '$title 2', '$title 3']) {
          await seedPack(db, uid: uid);
        }
        await db.packsDao.setPaused(1, true);
        return db.select(db.packs).get();
      });
      await pumpOnPhone(
        tester,
        Scaffold(
          body: SingleChildScrollView(child: StudyPacksLine(packs: packs!)),
        ),
        overrides: [dbProvider.overrideWithValue(db)],
        size: size,
        textScale: scale,
        locale: locale,
      );
      await settleDb(tester);
      await tester.tap(find.byType(StudyPacksLine));
      await settleDb(tester);
      expect(find.byType(StudyPacksSheet), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('$title 3'),
        200,
        scrollable: find.descendant(
          of: find.byType(StudyPacksSheet),
          matching: find.byType(Scrollable),
        ),
      );
      expect(tester.takeException(), isNull);
      await closeApp(tester);
    });
  }
}
