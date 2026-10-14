import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Audit F-27: screens take their text from the ARB files, so Russian,
/// Spanish, German and Arabic users don't see English mixed in.
void main() {
  test('presentation code has no hard-coded English UI text', () {
    // Text('Word ...'), title: 'Word ...', tooltip: 'Word ...' and so on,
    // including the literal on the next line.
    final literal = RegExp(
      r"""(Text|SnackBar|tooltip:|label:|title:|labelText:|hintText:)\(?\s*['"][A-Z][a-z]+[ a-z]""",
    );
    final offenders = <String>[];
    for (final dir in ['lib/features', 'lib/core/presentation']) {
      for (final f in Directory(dir).listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        if (!f.path.contains('presentation')) continue;
        for (final m in literal.allMatches(f.readAsStringSync())) {
          offenders.add('${f.path}: ${m.group(0)!.replaceAll('\n', ' ')}');
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
