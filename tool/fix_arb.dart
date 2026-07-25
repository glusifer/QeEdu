import 'dart:convert';
import 'dart:io';

void main() {
  final arbFile = File('lib/l10n/app_en.arb');
  final Map<String, dynamic> arbMap =
      jsonDecode(arbFile.readAsStringSync()) as Map<String, dynamic>;

  final dir = Directory('lib');
  final regex = RegExp(r'context\.l10n\.([a-zA-Z0-9_]+)');

  for (final file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      final content = file.readAsStringSync();
      final matches = regex.allMatches(content);
      for (final match in matches) {
        final key = match.group(1)!;
        if (!arbMap.containsKey(key)) {
          // just use the key as a placeholder text
          arbMap[key] = key;
        }
      }
    }
  }

  arbFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(arbMap));
  print('Added missing keys to app_en.arb');
}
