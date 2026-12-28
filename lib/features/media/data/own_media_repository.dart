import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';

final ownMediaRepositoryProvider = Provider<OwnMediaRepository>(
  (ref) =>
      OwnMediaRepository(ref.watch(dbProvider), ref.watch(mediaStoreProvider)),
);

/// A picture or video the learner added to a question.
typedef OwnMedia = ({int id, MediaItem item});

/// Pictures and videos the learner added. They belong to the question like a
/// note does, so an update of the pack leaves them alone.
class OwnMediaRepository {
  const OwnMediaRepository(this._db, this._store);

  final QeDatabase _db;
  final MediaStore _store;

  /// Copies [file] into the app and shows it with the question. Throws a
  /// [MediaException] when the app can't use it.
  Future<void> add(
    int questionId,
    File file, {
    MediaPlace place = MediaPlace.question,
  }) async {
    final incoming = await _store.openIncoming();
    try {
      final copy = await _copy(file.path, incoming.path);
      final size = await MediaStore.measure(
        File('${incoming.path}/${copy.file}'),
        copy.type.kind,
      );
      await _db.transaction(() async {
        await _store.adopt(incoming);
        await _db
            .into(_db.attachments)
            .insert(
              AttachmentsCompanion.insert(
                questionId: questionId,
                kind: copy.type.kind.name,
                path: copy.file,
                hash: copy.file.split('.').first,
                bytes: copy.bytes,
                place: Value(place.name),
                width: Value(size?.width),
                height: Value(size?.height),
              ),
            );
      });
    } finally {
      await _store.discard(incoming);
    }
  }

  static Future<MediaCopy> _copy(String from, String to) =>
      Isolate.run(() => copyMedia(fileBlocks(File(from)), Directory(to)));

  Future<void> move(int id, MediaPlace place) =>
      (_db.update(_db.attachments)..where((a) => a.id.equals(id))).write(
        AttachmentsCompanion(place: Value(place.name)),
      );

  Future<void> remove(int id) async {
    await (_db.delete(_db.attachments)..where((a) => a.id.equals(id))).go();
    await _store.collectGarbage(_db);
  }

  /// All of them by question, oldest first: one query, so a session has them
  /// ready before the question appears.
  Stream<Map<int, List<OwnMedia>>> watchAll() {
    final query = _db.select(_db.attachments)
      ..orderBy([(a) => OrderingTerm.asc(a.id)]);
    return query.watch().map((rows) {
      final byQuestion = <int, List<OwnMedia>>{};
      for (final row in rows) {
        byQuestion.putIfAbsent(row.questionId, () => []).add((
          id: row.id,
          item: MediaItem(
            name: row.path,
            place: row.place == MediaPlace.explanation.name
                ? MediaPlace.explanation
                : MediaPlace.question,
            file: row.path,
            kind: row.kind == MediaKind.video.name
                ? MediaKind.video
                : MediaKind.image,
            bytes: row.bytes,
            width: row.width,
            height: row.height,
          ),
        ));
      }
      return byQuestion;
    });
  }
}

final _allOwnMediaProvider = StreamProvider<Map<int, List<OwnMedia>>>(
  (ref) => ref.watch(ownMediaRepositoryProvider).watchAll(),
);

final ownMediaProvider = Provider.autoDispose.family<List<OwnMedia>, int>(
  (ref, questionId) =>
      ref.watch(_allOwnMediaProvider).valueOrNull?[questionId] ?? const [],
);
