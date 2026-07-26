import 'pack_csv_parser.dart';
import 'parsed_pack.dart';

abstract interface class ImportSourceAdapter {
  String get sourceType;
  Future<ParsedPack> parse(dynamic input);
}

class CsvFileImportAdapter implements ImportSourceAdapter {
  @override
  String get sourceType => 'csv';

  @override
  Future<ParsedPack> parse(dynamic input) async {
    final parser = PackCsvParser();
    return await parser.parseString(input as String);
  }
}

class CsvPasteImportAdapter implements ImportSourceAdapter {
  @override
  String get sourceType => 'csv_paste';

  @override
  Future<ParsedPack> parse(dynamic input) async {
    final parser = PackCsvParser();
    return await parser.parseString(input as String);
  }
}

class AiPasteImportAdapter implements ImportSourceAdapter {
  @override
  String get sourceType => 'ai_paste';

  @override
  Future<ParsedPack> parse(dynamic input) async {
    final parser = PackCsvParser();
    return await parser.parseString(input as String);
  }
}
