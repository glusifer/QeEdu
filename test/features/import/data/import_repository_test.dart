import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';

void main() {
  late QeDatabase db;
  late ImportRepository repository;

  setUp(() {
    db = QeDatabase.forTesting(NativeDatabase.memory());
    repository = ImportRepository(db, const SystemClock());
  });

  tearDown(() async {
    await db.close();
  });

  test('M7 Import Repository update scenario', () async {
    const csvContent1 = '''# schema: qe-csv/1
# pack_id: test-conflict
# title: Test Pack 1
# version: 1
# language: en
id,type,question,option_a,option_b,correct
q1,single,Question 1,A,B,A''';

    final parser = PackCsvParser();
    final pack1 = await parser.parseString(csvContent1);

    if (pack1.hasErrors || pack1.metadata == null) {
      debugPrint('Pack 1 Findings: ${pack1.findings}');
    }

    // First import
    await repository.writeNewPack(pack1);

    // Check if it exists
    final version1 = await repository.getExistingPackVersion('test-conflict');
    expect(version1, 1);

    // Simulate overwrite with new version
    const csvContent2 = '''# schema: qe-csv/1
# pack_id: test-conflict
# title: Test Pack 2
# version: 2
# language: en
id,type,question,option_a,option_b,correct
q1,single,Question 1,A,B,A
q2,single,Question 2,A,B,B''';

    final parser2 = PackCsvParser();
    final pack2 = await parser2.parseString(csvContent2);

    // Should return existing version
    final existingVersion = await repository.getExistingPackVersion(
      'test-conflict',
    );
    expect(existingVersion, 1);

    // Second import (Overwrite)
    await repository.writeNewPack(pack2);

    // Verify overwrite
    final version2 = await repository.getExistingPackVersion('test-conflict');
    expect(version2, 2);

    // Verify questions count (since insertOrReplace or insertOrIgnore handles duplicates)
    final questions = await db.select(db.questions).get();
    expect(questions.length, 2);
  });
}
