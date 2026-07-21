import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  final db = ref.watch(dbProvider);
  return LibraryRepository(db);
});

final packsStreamProvider = StreamProvider<List<Pack>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchAllPacks();
});

final questionsStreamProvider = StreamProvider.family<List<QuestionWithTopic>, int>((ref, packId) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchQuestions(packId);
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

  Stream<List<QuestionWithTopic>> watchQuestions(int packId) {
    return _db.questionsDao.watchQuestionsWithTopics(packId);
  }

  Future<void> renamePack(int packId, String newTitle) async {
    await _db.packsDao.renamePack(packId, newTitle);
  }
}
