import 'dart:io';

void main() {
  final libDir = Directory('lib');
  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  int changedFiles = 0;
  for (final file in files) {
    String content = file.readAsStringSync();
    bool changed = false;

    // Edge cases where only left and/or right are used in EdgeInsets.only
    content = content.replaceAllMapped(RegExp(r'EdgeInsets\.only\(([^)]*)\)'), (
      match,
    ) {
      final args = match.group(1)!;
      if (args.contains('left:') || args.contains('right:')) {
        final String newArgs = args
            .replaceAll('left:', 'start:')
            .replaceAll('right:', 'end:');
        changed = true;
        return 'EdgeInsetsDirectional.only($newArgs)';
      }
      return match.group(0)!;
    });

    // Handle EdgeInsets.fromLTRB
    content = content.replaceAllMapped(
      RegExp(
        r'EdgeInsets\.fromLTRB\(([^,]+),\s*([^,]+),\s*([^,]+),\s*([^)]+)\)',
      ),
      (match) {
        changed = true;
        return 'EdgeInsetsDirectional.fromSTEB(${match.group(1)}, ${match.group(2)}, ${match.group(3)}, ${match.group(4)})';
      },
    );

    if (changed) {
      file.writeAsStringSync(content);
      changedFiles++;
    }
  }
  print('Updated insets in $changedFiles files.');
}
