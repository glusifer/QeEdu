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

  test('the template in docs can be imported as it is', () async {
    final template = File('docs/pack_template.csv').readAsStringSync();
    final result = await PackCsvParser().parseString(template);
    expect(result.findings, isEmpty);
    expect(result.questions, hasLength(3));
  });

  test('a row with a missing field says how many it needs', () async {
    final template = File('docs/pack_template.csv').readAsStringSync();
    final result = await PackCsvParser().parseString(
      template.replaceFirst('capitals,,,,', 'capitals,,,'),
    );
    expect(
      '${result.findings.single}',
      allOf(
        contains('E-020'),
        contains('expected 19 fields like the header row, found 18'),
      ),
    );
  });
}
