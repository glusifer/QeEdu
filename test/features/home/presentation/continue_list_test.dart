import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';

import '../../../support/study_db.dart';

/// "Continue learning" on Home (audit G-13).
void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<void> studied(int questionId, int at) => setReviewState(
    db,
    questionId,
    ReviewStatesCompanion(lastReviewedAt: Value(at)),
  );

  Future<List<String>> packs() async =>
      (await db.packsDao.getPacksToContinue(3)).map((p) => p.packUid).toList();

  test('lists the packs studied last, not the ones imported first', () async {
    for (final uid in ['a', 'b', 'c', 'd']) {
      await seedPack(db, uid: uid); // One question each: 1, 2, 3, 4.
    }
    await studied(4, 300);
    await studied(2, 200);
    await (db.update(db.packs)..where((p) => p.packUid.equals('c'))).write(
      const PacksCompanion(importedAt: Value(50)),
    );
    // A new pack nobody has opened comes after the studied ones.
    expect(await packs(), ['d', 'b', 'c']);
  });

  test('lists a pack right after its import, before it is studied', () async {
    final pack = await PackCsvParser().parseString(
      File('assets/packs/sample_pack.csv').readAsStringSync(),
    );
    final staging = StagingRepository(db);
    final batch = await staging.createBatch(
      sourceType: 'csv',
      sourceName: 'sample',
      packUid: pack.metadata!.packId,
    );
    await staging.stageParsedPack(batch, pack);
    await staging.commitBatchChunked(batchId: batch, pack: pack);
    expect(await packs(), [pack.metadata!.packId]);
  });

  test('leaves archived packs out', () async {
    await seedPack(db, uid: 'a');
    await seedPack(db, uid: 'b');
    await studied(1, 100);
    await (db.update(db.packs)..where((p) => p.packUid.equals('a'))).write(
      const PacksCompanion(isArchived: Value(true)),
    );
    expect(await packs(), ['b']);
  });
}
