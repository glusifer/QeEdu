import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';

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

  /// The starred collection first, then the others by name. Follows every
  /// change to their questions too.
  Stream<List<CollectionWithCount>> watchCollections() {
    final count = db.questions.id.count();
    final query =
        db.select(db.collections).join([
            leftOuterJoin(
              db.collectionItems,
              db.collectionItems.collectionId.equalsExp(db.collections.id),
              useColumns: false,
            ),
            leftOuterJoin(
              db.questions,
              db.questions.id.equalsExp(db.collectionItems.questionId) &
                  db.questions.isActive.equals(true),
              useColumns: false,
            ),
          ])
          ..addColumns([count])
          ..groupBy([db.collections.id])
          ..orderBy([
            OrderingTerm.desc(db.collections.isSystem),
            OrderingTerm.asc(db.collections.name),
          ]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          CollectionWithCount(
            collection: row.readTable(db.collections),
            questionCount: row.read(count)!,
          ),
      ],
    );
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
    )..where((t) => t.isSystem.equals(true))).getSingleOrNull();
    if (existing != null) return existing.id;
    final now = clock.now().millisecondsSinceEpoch;
    return db
        .into(db.collections)
        .insert(
          CollectionsCompanion.insert(
            name: 'Starred',
            isSystem: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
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

  /// The ids of all starred questions: one query for every star on screen.
  Stream<Set<int>> watchStarredIds() {
    final id = db.collectionItems.questionId;
    final query =
        db.selectOnly(db.collectionItems).join([
            innerJoin(
              db.collections,
              db.collections.id.equalsExp(db.collectionItems.collectionId),
              useColumns: false,
            ),
          ])
          ..addColumns([id])
          ..where(db.collections.isSystem.equals(true));
    return query.map((row) => row.read(id)!).watch().map((ids) => ids.toSet());
  }

  /// The ids of the collections that contain [questionId].
  Stream<Set<int>> watchCollectionsOf(int questionId) =>
      (db.select(db.collectionItems)
            ..where((t) => t.questionId.equals(questionId)))
          .map((item) => item.collectionId)
          .watch()
          .map((ids) => ids.toSet());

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

final collectionQuestionsProvider = StreamProvider.autoDispose
    .family<List<QuestionWithTopic>, int>((ref, collectionId) {
      return ref
          .watch(collectionsRepositoryProvider)
          .watchCollectionQuestions(collectionId);
    });

final _starredIdsProvider = StreamProvider<Set<int>>((ref) {
  return ref.watch(collectionsRepositoryProvider).watchStarredIds();
});

final isStarredProvider = Provider.autoDispose.family<bool, int>(
  (ref, questionId) =>
      ref.watch(_starredIdsProvider).valueOrNull?.contains(questionId) ?? false,
);

final questionCollectionsProvider = StreamProvider.autoDispose
    .family<Set<int>, int>(
      (ref, questionId) => ref
          .watch(collectionsRepositoryProvider)
          .watchCollectionsOf(questionId),
    );

/// Whether the question is in a collection of the learner's own, not counting
/// Starred.
final inOwnCollectionProvider = Provider.autoDispose.family<bool, int>((
  ref,
  questionId,
) {
  final ids =
      ref.watch(questionCollectionsProvider(questionId)).valueOrNull ??
      const <int>{};
  final collections =
      ref.watch(collectionsStreamProvider).valueOrNull ??
      const <CollectionWithCount>[];
  return collections.any(
    (c) => !c.collection.isSystem && ids.contains(c.collection.id),
  );
});
