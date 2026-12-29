import 'package:drift/drift.dart';
import '../qe_database.dart';
import '../tables.dart';

part 'packs_dao.g.dart';

@DriftAccessor(tables: [Packs, Topics])
class PacksDao extends DatabaseAccessor<QeDatabase> with _$PacksDaoMixin {
  PacksDao(super.db);

  Stream<List<Pack>> watchAllPacks() {
    return select(packs).watch();
  }

  /// The [limit] packs to go on with: the last studied first, then the newest.
  Future<List<Pack>> getPacksToContinue(int limit) {
    final lastStudied = db.reviewStates.lastReviewedAt.max();
    final query =
        select(packs).join([
            innerJoin(db.questions, db.questions.packId.equalsExp(packs.id)),
            innerJoin(
              db.reviewStates,
              db.reviewStates.questionId.equalsExp(db.questions.id),
            ),
          ])
          ..where(
            packs.isArchived.not() &
                packs.isPaused.not() &
                db.questions.isActive,
          )
          ..groupBy([packs.id])
          ..orderBy([
            OrderingTerm.desc(lastStudied),
            OrderingTerm.desc(packs.importedAt),
          ])
          ..limit(limit)
          ..addColumns([lastStudied]);
    return query.map((row) => row.readTable(packs)).get();
  }

  Future<String?> getLanguage(int id) {
    final query = selectOnly(packs)
      ..addColumns([packs.language])
      ..where(packs.id.equals(id));
    return query.map((row) => row.read(packs.language)).getSingleOrNull();
  }

  Future<int> insertPack(PacksCompanion pack) {
    return into(packs).insert(pack);
  }

  Future<void> updatePack(Pack pack) {
    return update(packs).replace(pack);
  }

  Future<int> deletePack(int id) {
    return (delete(packs)..where((t) => t.id.equals(id))).go();
  }

  /// Takes a pack out of daily study or back in. Its schedule stays.
  Future<void> setPaused(int id, bool paused) async {
    await (update(packs)..where((t) => t.id.equals(id))).write(
      PacksCompanion(isPaused: Value(paused)),
    );
  }

  /// Whether the learner paused every pack there is.
  Future<bool> allPaused() async {
    final paused = await (selectOnly(
      packs,
    )..addColumns([packs.isPaused])).map((r) => r.read(packs.isPaused)!).get();
    return paused.isNotEmpty && !paused.contains(false);
  }

  Future<void> renamePack(int id, String newTitle, {required int nowMs}) async {
    await (update(packs)..where((t) => t.id.equals(id))).write(
      PacksCompanion(title: Value(newTitle), updatedAt: Value(nowMs)),
    );
  }
}
