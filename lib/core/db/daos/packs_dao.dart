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

  Future<int> insertPack(PacksCompanion pack) {
    return into(packs).insert(pack);
  }

  Future<void> updatePack(Pack pack) {
    return update(packs).replace(pack);
  }

  Future<int> deletePack(int id) {
    return (delete(packs)..where((t) => t.id.equals(id))).go();
  }

  Future<void> renamePack(int id, String newTitle) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await (update(packs)..where((t) => t.id.equals(id))).write(
      PacksCompanion(
        title: Value(newTitle),
        updatedAt: Value(nowMs),
      ),
    );
  }
}
