import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

void main() {
  late QeDatabase database;

  setUp(() {
    database = QeDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('packs dao round-trip', () async {
    final dao = database.packsDao;

    // Initially empty
    final initialPacks = await dao.watchAllPacks().first;
    expect(initialPacks, isEmpty);

    // Insert a pack
    final packId = await dao.insertPack(
      PacksCompanion.insert(
        packUid: 'pack-123',
        title: 'Test Pack',
        schemaVersion: 1,
        questionCount: 0,
        importedAt: 0,
        updatedAt: 0,
      ),
    );

    expect(packId, isPositive);

    // Verify it's there
    final currentPacks = await dao.watchAllPacks().first;
    expect(currentPacks.length, 1);
    expect(currentPacks.first.packUid, 'pack-123');
    expect(currentPacks.first.title, 'Test Pack');
  });
}
