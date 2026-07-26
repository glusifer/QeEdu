import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/content_hash.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';

class ImportRepository {
  final QeDatabase _db;
  final Clock _clock;

  ImportRepository(this._db, this._clock);

  /// Checks if a pack exists by uid, returning its version string if found, or null.
  Future<int?> getExistingPackVersion(String packUid) async {
    final query = _db.select(_db.packs)
      ..where((t) => t.packUid.equals(packUid));
    final existing = await query.getSingleOrNull();
    return existing?.version;
  }

  /// Writes a fully parsed pack to the database using the DB-first chunked staging pipeline.
  /// Progress callback is invoked between 500-question batches.
  Future<void> writeNewPack(
    ParsedPack pack, {
    void Function(int processed, int total)? onProgress,
  }) async {
    final meta = pack.metadata;
    if (meta == null) throw Exception('Cannot write pack without metadata');

    final stagingRepo = StagingRepository(_db);
    final batchId = await stagingRepo.createBatch(
      sourceType: 'csv',
      sourceName: meta.title,
      packUid: meta.packId,
    );
    await stagingRepo.stageParsedPack(batchId, pack);
    await stagingRepo.commitBatchChunked(
      batchId: batchId,
      pack: pack,
      onProgress: onProgress,
    );
  }
}

final importRepositoryProvider = Provider<ImportRepository>((ref) {
  return ImportRepository(ref.watch(dbProvider), ref.watch(clockProvider));
});
