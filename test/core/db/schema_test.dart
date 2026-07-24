import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// Migration smoke test.
///
/// drift's [SchemaVerifier] cannot parse the FTS5 virtual table's shadow
/// tables (question_fts_data/_idx/_docsize/_config), so instead of the
/// dump-based verifier we open a fresh in-memory database. Opening runs the
/// full onCreate migration (regular tables + the FTS5 virtual table), and a
/// round-trip proves the resulting schema is usable.
void main() {
  test('fresh database builds schema (incl. FTS5) and round-trips', () async {
    final db = QeDatabase.forTesting(NativeDatabase.memory());

    // Forces onCreate to run.
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'smoke-pack',
            title: 'Smoke',
            schemaVersion: 1,
            questionCount: 0,
            importedAt: 0,
            updatedAt: 0,
          ),
        );

    final packs = await db.select(db.packs).get();
    expect(packs, hasLength(1));
    expect(packs.single.id, packId);

    await db.close();
  });
}
