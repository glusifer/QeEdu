import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/import/domain/import_source_adapter.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';

class TestJsonImportAdapter implements ImportSourceAdapter {
  @override
  String get sourceType => 'json_test';

  @override
  Future<ParsedPack> parse(dynamic input) async {
    final map = jsonDecode(input as String) as Map<String, dynamic>;
    final meta = map['metadata'] as Map<String, dynamic>;
    return ParsedPack(
      metadata: ParsedMetadata(
        packId: meta['packId'] as String,
        title: meta['title'] as String,
        version: meta['version'] as int,
        language: meta['language'] as String,
      ),
      questions: const [],
      findings: const [],
    );
  }
}

void main() {
  test('CsvFileImportAdapter returns csv sourceType', () {
    final adapter = CsvFileImportAdapter();
    expect(adapter.sourceType, equals('csv'));
  });

  test('TestJsonImportAdapter parses JSON string into ParsedPack', () async {
    final adapter = TestJsonImportAdapter();
    const jsonStr =
        '{"metadata":{"packId":"json-1","title":"JSON Pack","version":1,"language":"en"}}';
    final pack = await adapter.parse(jsonStr);

    expect(pack.metadata!.packId, equals('json-1'));
    expect(pack.metadata!.title, equals('JSON Pack'));
    expect(adapter.sourceType, equals('json_test'));
  });
}
