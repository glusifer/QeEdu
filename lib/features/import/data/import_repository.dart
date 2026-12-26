import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/media/data/media_store.dart';

class ImportRepository {
  final QeDatabase _db;
  final Clock _clock;
  final MediaStore? _media;

  ImportRepository(this._db, this._clock, [this._media]);

  Clock get clock => _clock;

  /// Checks if a pack exists by uid, returning its version string if found, or null.
  Future<int?> getExistingPackVersion(String packUid) async {
    final query = _db.select(_db.packs)
      ..where((t) => t.packUid.equals(packUid));
    final existing = await query.getSingleOrNull();
    return existing?.version;
  }

  /// Installs [pack], or updates it in place when it is already installed (see
  /// [StagingRepository.commitBatchChunked]). [batchId] is the batch the pack
  /// was staged into; without it the pack is staged here. [media] holds its
  /// pictures and videos, see PackReader.
  /// Progress callback is invoked between 500-question batches.
  Future<void> writeNewPack(
    ParsedPack pack, {
    int? batchId,
    Directory? media,
    void Function(int processed, int total)? onProgress,
  }) async {
    final meta = pack.metadata;
    if (meta == null) throw Exception('Cannot write pack without metadata');

    final stagingRepo = StagingRepository(_db);
    if (batchId == null) {
      batchId = await stagingRepo.createBatch(
        sourceType: 'csv',
        sourceName: meta.title,
        packUid: meta.packId,
      );
      await stagingRepo.stageParsedPack(batchId, pack);
    }
    await stagingRepo.commitBatchChunked(
      batchId: batchId,
      pack: pack,
      adoptMedia: media == null ? null : () => _media!.adopt(media),
      onProgress: onProgress,
    );
    await _db.compact();
  }
}

final importRepositoryProvider = Provider<ImportRepository>((ref) {
  return ImportRepository(
    ref.watch(dbProvider),
    ref.watch(clockProvider),
    ref.watch(mediaStoreProvider),
  );
});
