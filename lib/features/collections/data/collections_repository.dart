import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';

const String starredCollectionName = 'Starred';

final collectionsRepositoryProvider = Provider<CollectionsRepository>((ref) {
  return CollectionsRepository(ref.watch(dbProvider), ref.watch(clockProvider));
});

/// A collection bundled with its member count — used by the Collections list.
class CollectionWithCount {
  final Collection collection;
  final int questionCount;

  const CollectionWithCount({
    required this.collection,
    required this.questionCount,
  });
}

class CollectionsRepository {
  final QeDatabase db;
  final Clock clock;

  const CollectionsRepository(this.db, this.clock);

  Stream<List<CollectionWithCount>> watchCollections() {
    final query = db.select(db.collections)
      ..orderBy([
        (t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc),
      ]);

    return query.watch().asyncMap((rows) async {
      final result = <CollectionWithCount>[];
      for (final c in rows) {
        final ids = await getQuestionIds(c.id);
        result.add(
          CollectionWithCount(collection: c, questionCount: ids.length),
        );
      }
      return result;
    });
  }

  Future<int> createCollection(String name) async {
    final now = clock.now().millisecondsSinceEpoch;
    return db
        .into(db.collections)
        .insert(
          CollectionsCompanion.insert(
            name: name,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> renameCollection(int id, String name) async {
    await (db.update(db.collections)..where((t) => t.id.equals(id))).write(
      CollectionsCompanion(
        name: Value(name),
        updatedAt: Value(clock.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> deleteCollection(int id) async {
    await (db.delete(db.collections)..where((t) => t.id.equals(id))).go();
  }

  Future<int> getOrCreateStarredCollectionId() async {
    final existing = await (db.select(
      db.collections,
    )..where((t) => t.name.equals(starredCollectionName))).getSingleOrNull();
    if (existing != null) return existing.id;
    return createCollection(starredCollectionName);
  }

  Future<void> addQuestion(int collectionId, int questionId) async {
    await db
        .into(db.collectionItems)
        .insertOnConflictUpdate(
          CollectionItemsCompanion.insert(
            collectionId: collectionId,
            questionId: questionId,
            addedAt: clock.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> removeQuestion(int collectionId, int questionId) async {
    await (db.delete(db.collectionItems)..where(
          (t) =>
              t.collectionId.equals(collectionId) &
              t.questionId.equals(questionId),
        ))
        .go();
  }

  /// Whether [questionId] is a member of the implicit "Starred" collection.
  ///
  /// A point lookup rather than a `watch()` stream on purpose: this is read once
  /// per rendered question row, and a stream per row would hold one live drift
  /// query per visible list item. Callers invalidate [isStarredProvider] after
  /// [toggleStarred] — the same pattern `questionNoteProvider` uses.
  Future<bool> isStarred(int questionId) async {
    final query =
        db.select(db.collectionItems).join([
            innerJoin(
              db.collections,
              db.collections.id.equalsExp(db.collectionItems.collectionId),
            ),
          ])
          ..where(db.collections.name.equals(starredCollectionName))
          ..where(db.collectionItems.questionId.equals(questionId));

    final rows = await query.get();
    return rows.isNotEmpty;
  }

  Future<void> toggleStarred(int questionId) async {
    final starredId = await getOrCreateStarredCollectionId();
    final existing =
        await (db.select(db.collectionItems)..where(
              (t) =>
                  t.collectionId.equals(starredId) &
                  t.questionId.equals(questionId),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await removeQuestion(starredId, questionId);
    } else {
      await addQuestion(starredId, questionId);
    }
  }

  Stream<List<QuestionWithTopic>> watchCollectionQuestions(int collectionId) {
    final query =
        db.select(db.collectionItems).join([
            innerJoin(
              db.questions,
              db.questions.id.equalsExp(db.collectionItems.questionId),
            ),
            innerJoin(db.topics, db.topics.id.equalsExp(db.questions.topicId)),
          ])
          ..where(db.collectionItems.collectionId.equals(collectionId))
          ..where(db.questions.isActive.equals(true))
          ..orderBy([
            OrderingTerm(
              expression: db.collectionItems.addedAt,
              mode: OrderingMode.desc,
            ),
          ]);

    return query.watch().map((rows) {
      return rows
          .map(
            (r) => QuestionWithTopic(
              r.readTable(db.questions),
              r.readTable(db.topics),
            ),
          )
          .toList();
    });
  }

  /// The collection's questions, newest first, without those a pack update
  /// removed.
  Future<List<int>> getQuestionIds(int collectionId) async {
    final id = db.collectionItems.questionId;
    final query =
        db.selectOnly(db.collectionItems).join([
            innerJoin(
              db.questions,
              db.questions.id.equalsExp(id),
              useColumns: false,
            ),
          ])
          ..addColumns([id])
          ..where(db.collectionItems.collectionId.equals(collectionId))
          ..where(db.questions.isActive.equals(true))
          ..orderBy([
            OrderingTerm(
              expression: db.collectionItems.addedAt,
              mode: OrderingMode.desc,
            ),
          ]);
    return query.map((row) => row.read(id)!).get();
  }
}

final collectionsStreamProvider = StreamProvider<List<CollectionWithCount>>((
  ref,
) {
  return ref.watch(collectionsRepositoryProvider).watchCollections();
});

final collectionQuestionsProvider =
    StreamProvider.family<List<QuestionWithTopic>, int>((ref, collectionId) {
      return ref
          .watch(collectionsRepositoryProvider)
          .watchCollectionQuestions(collectionId);
    });

final isStarredProvider = FutureProvider.family<bool, int>((ref, questionId) {
  return ref.watch(collectionsRepositoryProvider).isStarred(questionId);
});
