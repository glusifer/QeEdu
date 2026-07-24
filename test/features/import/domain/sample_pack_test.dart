import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';

void main() {
  test('bundled sample pack parses with zero errors', () async {
    final content = File('assets/packs/sample_pack.csv').readAsStringSync();
    final result = await PackCsvParser().parseString(content);
    final errors = result.findings.where((f) => f.isError).toList();
    expect(
      errors,
      isEmpty,
      reason: errors.map((f) => '${f.code.code} ${f.code.message}').join('\n'),
    );
    expect(result.metadata?.packId, 'sample-pack-001');
    expect(result.questions.length, 10);
  });
}
