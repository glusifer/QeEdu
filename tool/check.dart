// Local quality gate. There is no hosted CI: run this before every push.
//
//   dart run tool/check.dart            # format, analyze, unit/widget tests
//   dart run tool/check.dart --device   # ...plus Patrol tests on the
//                                        # connected Android device
//
// Golden images are rendered on Windows (the reference machine), so the
// `golden` tag is skipped on other hosts where font rasterisation differs.
// The `perf` harnesses are opt-in: `flutter test -t perf`.
import 'dart:io';

Future<void> main(List<String> args) async {
  final withDevice = args.contains('--device');

  final testArgs = ['test', '--coverage', '-x', 'perf'];
  if (!Platform.isWindows) testArgs.addAll(['-x', 'golden']);

  final steps = <(String, String, List<String>)>[
    ('Dependencies', 'flutter', ['pub', 'get']),
    (
      'Format',
      'dart',
      [
        'format',
        '--output=none',
        '--set-exit-if-changed',
        'lib',
        'test',
        'tool',
      ],
    ),
    ('Analyze', 'flutter', ['analyze', '--fatal-infos']),
    ('Tests', 'flutter', testArgs),
    ('Engine coverage', 'dart', ['run', 'tool/coverage_gate.dart']),
    // Via pub so the gate works without Pub's bin folder on PATH.
    if (withDevice)
      (
        'Patrol (device)',
        'dart',
        ['pub', 'global', 'run', 'patrol_cli:main', 'test'],
      ),
  ];

  for (final (name, exe, stepArgs) in steps) {
    stdout.writeln('\n== $name: $exe ${stepArgs.join(' ')}');
    final process = await Process.start(
      exe,
      stepArgs,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
      // Patrol CLI collects usage analytics unless told not to.
      environment: const {'PATROL_ANALYTICS_ENABLED': 'false'},
    );
    final code = await process.exitCode;
    if (code != 0) {
      stderr.writeln('\nFAILED: $name (exit $code)');
      exit(code);
    }
  }
  stdout.writeln('\nAll checks passed.');
}
