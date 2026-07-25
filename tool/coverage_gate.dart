import 'dart:io';

void main() {
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) {
    print('coverage/lcov.info not found');
    exit(1);
  }

  final lines = file.readAsLinesSync();
  bool inEngineFolder = false;
  int linesFound = 0;
  int linesHit = 0;

  for (final line in lines) {
    if (line.startsWith('SF:')) {
      inEngineFolder = line
          .replaceAll('\\', '/')
          .contains('lib/features/learning/domain/srs_engine.dart');
    }
    if (inEngineFolder) {
      if (line.startsWith('LF:')) {
        linesFound += int.parse(line.substring(3));
      }
      if (line.startsWith('LH:')) {
        linesHit += int.parse(line.substring(3));
      }
    }
  }

  if (linesFound == 0) {
    print('No lines found in engine folder!');
    exit(1);
  }

  final coverage = (linesHit / linesFound) * 100;
  print('Engine coverage: ${coverage.toStringAsFixed(2)}%');

  if (coverage < 100.0) {
    print(
      'ERROR: Engine coverage is below 100% ($linesHit/$linesFound lines hit).',
    );
    exit(1);
  }

  print('SUCCESS: Engine coverage is 100%!');
}
