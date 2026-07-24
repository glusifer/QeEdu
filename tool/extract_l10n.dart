import 'dart:io';
import 'dart:convert';

void main() async {
  final libDir = Directory('lib');
  final arbFile = File('lib/l10n/app_en.arb');

  Map<String, dynamic> arb = {};
  if (arbFile.existsSync()) {
    arb = jsonDecode(arbFile.readAsStringSync()) as Map<String, dynamic>;
  } else {
    arb['@@locale'] = 'en';
  }

  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  final textRegex = RegExp(r"const\s*Text\('([^']+)'\)|Text\('([^']+)'\)");

  int extractedCount = 0;

  for (final file in files) {
    String content = file.readAsStringSync();
    bool changed = false;
    bool needsImport = false;

    // Check if the file has any matches
    if (!textRegex.hasMatch(content)) continue;

    content = content.replaceAllMapped(textRegex, (match) {
      final text = match.group(1) ?? match.group(2)!;
      // Skip empty or purely numeric/variable strings
      if (text.trim().isEmpty ||
          RegExp(r'^[0-9\.\s]+$').hasMatch(text) ||
          text.contains(r'$')) {
        return match.group(0)!;
      }

      // Convert to camelCase key
      String key = text
          .replaceAll(RegExp(r'[^a-zA-Z0-9 ]'), '')
          .split(' ')
          .map((w) {
            if (w.isEmpty) return '';
            return w[0].toUpperCase() + w.substring(1).toLowerCase();
          })
          .join('');

      if (key.isEmpty) return match.group(0)!;

      key = key[0].toLowerCase() + key.substring(1);

      // Ensure unique key if conflict
      String finalKey = key;
      int i = 2;
      while (arb.containsKey(finalKey) && arb[finalKey] != text) {
        finalKey = '$key$i';
        i++;
      }

      arb[finalKey] = text;
      changed = true;
      needsImport = true;

      // We removed const from the match since we use Text(context.l10n.key)
      return "Text(context.l10n.$finalKey)";
    });

    if (changed) {
      // Very naive import insertion
      if (needsImport &&
          !content.contains("package:qe_edu/core/utils/l10n_extension.dart")) {
        // Find last import
        final lastImport = content.lastIndexOf(
          RegExp(r"^import\s+'.+';$", multiLine: true),
        );
        if (lastImport != -1) {
          final endOfImport = content.indexOf('\n', lastImport) + 1;
          content =
              content.substring(0, endOfImport) +
              "import 'package:qe_edu/core/utils/l10n_extension.dart';\n" +
              content.substring(endOfImport);
        } else {
          content =
              "import 'package:qe_edu/core/utils/l10n_extension.dart';\n\n" +
              content;
        }
      }
      file.writeAsStringSync(content);
      extractedCount++;
    }
  }

  arbFile.writeAsStringSync(JsonEncoder.withIndent('  ').convert(arb));
  print('Extracted strings from $extractedCount files.');
}
