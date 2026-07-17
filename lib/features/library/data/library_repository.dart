import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  final db = ref.watch(dbProvider);
  return LibraryRepository(db);
});

final packsStreamProvider = StreamProvider<List<Pack>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchAllPacks();
});

class LibraryRepository {
  final QeDatabase _db;

  LibraryRepository(this._db);

  Stream<List<Pack>> watchAllPacks() {
    return _db.packsDao.watchAllPacks();
  }

  Future<void> deletePack(int id) async {
    await _db.packsDao.deletePack(id);
  }
}
