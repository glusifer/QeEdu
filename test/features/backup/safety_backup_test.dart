import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/pack_detail_screen.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TickingClock implements Clock {
  DateTime _now = DateTime(2026, 12, 23, 9);

  @override
  DateTime now() => _now = _now.add(const Duration(seconds: 1));
}

/// A copy of everything exists before anything replaces it (audit O-F1).
void main() {
  late Directory root;
  late Directory safetyFolder;
  late SharedPreferences prefs;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('safety_test');
    for (final name in ['tmp', 'docs']) {
      await Directory(p.join(root.path, name)).create();
    }
    safetyFolder = Directory(p.join(root.path, 'support', 'SafetyBackups'));
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() => root.delete(recursive: true));

  Directory dir(String name) => Directory(p.join(root.path, name));

  QeDatabase open() => QeDatabase.forTesting(
    NativeDatabase(File(p.join(root.path, 'docs', qeDatabaseFileName))),
  );

  SafetyBackupService serviceFor(QeDatabase db, {Clock? clock}) =>
      SafetyBackupService(
        db,
        clock ?? _TickingClock(),
        folder: safetyFolder,
        tempDir: dir('tmp'),
        appDocDir: dir('docs'),
      );

  Future<int> insertPack(QeDatabase db, String title) => db
      .into(db.packs)
      .insert(
        PacksCompanion.insert(
          packUid: title,
          title: title,
          schemaVersion: 1,
          questionCount: 0,
          importedAt: 0,
          updatedAt: 0,
        ),
      );

  test('restores the data as it was when the copy was made', () async {
    var db = open();
    final id = await insertPack(db, 'ISO 9001');
    final copy = await serviceFor(db).create();
    await db.packsDao.deletePack(id);

    await serviceFor(db).restore(copy!);

    db = open();
    expect((await db.select(db.packs).getSingle()).title, 'ISO 9001');
    await db.close();
  });

  test('keeps the last three and leaves no temporary files', () async {
    final db = open();
    final service = serviceFor(db);
    final copies = <File>[];
    for (var i = 0; i < 5; i++) {
      final copy = (await service.create())!;
      await copy.setLastModified(DateTime(2026, 12, 1 + i));
      copies.add(copy);
    }

    expect(
      (await service.list()).map((b) => b.file.path),
      copies.reversed.take(3).map((f) => f.path),
    );
    expect(dir('tmp').listSync(), isEmpty);
    await db.close();
  });

  test('a copy that cannot be made does not stop the action', () async {
    final db = open();
    // A file where the folder should be.
    await safetyFolder.parent.create();
    await File(safetyFolder.path).writeAsString('');

    expect(await serviceFor(db).create(), isNull);
    await db.close();
  });

  test(
    'a restore first copies the data it replaces, a refused one does not',
    () async {
      final db = open();
      final service = serviceFor(db);
      final backup = (await service.create())!;
      final elsewhere = await backup.rename(p.join(root.path, 'mine.qebackup'));
      final broken = File(p.join(root.path, 'broken.qebackup'));
      await broken.writeAsString('no');

      Future<bool> restore(File file) => RestoreFlow.executeRestore(
        file,
        db,
        _TickingClock(),
        tempDir: dir('tmp'),
        appDocDir: dir('docs'),
        prefs: prefs,
        beforeSwap: service.create,
      );

      await expectLater(restore(broken), throwsA(isA<RestoreException>()));
      expect(await service.list(), isEmpty);

      await restore(elsewhere);
      expect(await service.list(), hasLength(1));
    },
  );

  testWidgets('a deleted pack comes back with Undo', (tester) async {
    await tester.runAsync(() async {
      final db = open();
      await insertPack(db, 'ISO 9001');
      await db.close();
    });

    QeDatabase? db;
    await tester.pumpWidget(
      AppRestartScope(
        createContainer: () {
          final opened = db = open();
          return ProviderContainer(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              dbProvider.overrideWithValue(opened),
              safetyBackupProvider.overrideWithValue(serviceFor(opened)),
            ],
          );
        },
        child: _App(),
      ),
    );

    // Real file and database work: real time has to pass, and the test's own
    // clock has to move for what was started inside it.
    Future<void> settleUntil(bool Function() done) async {
      final watch = Stopwatch()..start();
      while (!done() && watch.elapsed < const Duration(seconds: 30)) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(done(), isTrue);
    }

    Future<void> settle(Finder until) =>
        settleUntil(() => until.evaluate().isNotEmpty);

    await settle(find.text('packs: ISO 9001'));
    await tester.tap(find.text('packs: ISO 9001'));
    await settle(find.byType(PopupMenuButton<String>));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Pack?'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));

    await settle(find.text('"ISO 9001" deleted'));
    await settle(find.text('packs: '));
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Undo'));
    await settle(find.text('packs: ISO 9001'));

    await tester.pumpWidget(const SizedBox());
    var closed = false;
    unawaited(db!.close().then((_) => closed = true));
    await settleUntil(() => closed);
  });
}

class _App extends StatelessWidget {
  final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Consumer(
          builder: (context, ref, _) {
            final packs = ref.watch(packsStreamProvider).value ?? const [];
            return Scaffold(
              body: TextButton(
                onPressed: () => context.go('/pack'),
                child: Text('packs: ${packs.map((p) => p.title).join()}'),
              ),
            );
          },
        ),
        routes: [
          GoRoute(
            path: 'pack',
            builder: (_, _) => const PackDetailScreen(packId: 1),
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routerConfig: _router,
    localizationsDelegates: qeLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  );
}
