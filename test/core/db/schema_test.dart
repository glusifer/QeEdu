import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('upgrade from v1 to v1 does not crash', () async {
    final connection = await verifier.startAt(1);
    final db = QeDatabase.forTesting(connection);
    
    // In drift 2.x, migrating to the same schema version is a no-op that just verifies schema
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });
}

class GeneratedHelper implements SchemaInstantiationHelper {
  @override
  DatabaseConnection userConnection(DatabaseConnection database) {
    return database;
  }

  @override
  Future<void> insertSchemaVersion(DatabaseConnection database, int version) async {
    // We don't have multiple generated versions yet.
  }

  @override
  GeneratedDatabase databaseForVersion(QueryExecutor db, int version) {
    return QeDatabase.forTesting(db);
  }

  @override
  Future<void> runMigration(DatabaseConnection database, int version) async {
    // Only testing schema dump matches v1.
  }
}
