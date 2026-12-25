import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';
import 'package:qe_edu/features/import/presentation/import_wizard_screen.dart';
import 'package:qe_edu/l10n/app_localizations_en.dart';

import '../../../support/study_db.dart';

String _csv(int questions) =>
    '# schema: qe-csv/1\n# pack_id: big\n# title: Big\n# version: 1\n'
    '# language: en\n'
    'id,type,question,option_a,option_b,correct,explanation,topic\n'
    '${[for (var i = 0; i < questions; i++) 'q$i,single,Q$i ${'x' * 300},A,B,A,${'y' * 900},T'].join('\n')}';

/// An import used to leave a second copy of the pack in the database for good
/// (audit C-20).
void main() {
  test('an import leaves no second copy behind', () async {
    final folder = await Directory.systemTemp.createTemp('staged_rows');
    final file = File('${folder.path}/qe.sqlite');
    final db = QeDatabase.forTesting(NativeDatabase(file));
    final pack = await PackCsvParser().parseString(_csv(4000));
    await ImportRepository(db, const SystemClock()).writeNewPack(pack);

    expect(await db.select(db.questions).get(), hasLength(4000));
    expect(await db.select(db.stagedQuestions).get(), isEmpty);
    final free = await db.customSelect('PRAGMA freelist_count').getSingle();
    expect(free.data.values.single, lessThan(100));
    // Search still finds the questions after the file was rewritten.
    final hits = await db
        .customSelect("SELECT rowid FROM question_fts WHERE stem MATCH 'Q3999'")
        .get();
    expect(hits, hasLength(1));
    await db.close();
    await folder.delete(recursive: true);
  });

  group('a pack that was only looked at leaves nothing', () {
    late QeDatabase db;
    late ProviderContainer container;

    setUp(() async {
      db = memoryDb();
      container = ProviderContainer(
        overrides: [dbProvider.overrideWithValue(db)],
      );
      container.listen(importProvider, (_, _) {});
      await container
          .read(importProvider.notifier)
          .parseContent(_csv(3), AppLocalizationsEn());
      expect(await db.select(db.stagedQuestions).get(), hasLength(3));
    });

    tearDown(() => db.close());

    test('after Cancel', () async {
      container.read(importProvider.notifier).reset();
      await pumpEventQueue();
      expect(await db.select(db.stagedQuestions).get(), isEmpty);
      container.dispose();
    });

    test('after leaving the screen', () async {
      container.dispose();
      await pumpEventQueue();
      expect(await db.select(db.stagedQuestions).get(), isEmpty);
    });
  });
}
