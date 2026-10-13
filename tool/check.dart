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
  final env = <String, String>{
    // Patrol CLI collects usage analytics unless told not to.
    'PATROL_ANALYTICS_ENABLED': 'false',
  };
  final patrolArgs = ['pub', 'global', 'run', 'patrol_cli:main', 'test'];
  if (withDevice) {
    final adb = _platformTools();
    if (adb != null) {
      // Patrol shells out to `adb`; make it findable without a PATH change.
      final sep = Platform.isWindows ? ';' : ':';
      env['PATH'] = '${adb.path}$sep${Platform.environment['PATH'] ?? ''}';
      // With exactly one Android device attached, pick it so Patrol doesn't
      // prompt (desktop browsers also show up as Flutter devices).
      final serials = await _adbSerials(adb);
      if (serials.length == 1) patrolArgs.addAll(['--device', serials.single]);
    }
  }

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
        'patrol_test',
      ],
    ),
    ('Analyze', 'flutter', ['analyze', '--fatal-infos']),
    ('Tests', 'flutter', testArgs),
    ('Engine coverage', 'dart', ['run', 'tool/coverage_gate.dart']),
    // Via pub so the gate works without Pub's bin folder on PATH.
    if (withDevice) ('Patrol (device)', 'dart', patrolArgs),
  ];

  for (final (name, exe, stepArgs) in steps) {
    stdout.writeln('\n== $name: $exe ${stepArgs.join(' ')}');
    final process = await Process.start(
      exe,
      stepArgs,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
      environment: env,
    );
    final code = await process.exitCode;
    if (code != 0) {
      stderr.writeln('\nFAILED: $name (exit $code)');
      exit(code);
    }
  }
  stdout.writeln('\nAll checks passed.');
}

/// The Android SDK `platform-tools` directory, if it can be located.
Directory? _platformTools() {
  final env = Platform.environment;
  final candidates = [
    env['ANDROID_HOME'],
    env['ANDROID_SDK_ROOT'],
    if (env['LOCALAPPDATA'] != null) '${env['LOCALAPPDATA']}\\Android\\Sdk',
    if (env['HOME'] != null) '${env['HOME']}/Android/Sdk',
    if (env['HOME'] != null) '${env['HOME']}/Library/Android/sdk',
  ];
  for (final sdk in candidates.whereType<String>()) {
    final dir = Directory('$sdk${Platform.pathSeparator}platform-tools');
    if (dir.existsSync()) return dir;
  }
  return null;
}

/// Serials of Android devices that are attached and authorised.
Future<List<String>> _adbSerials(Directory platformTools) async {
  final adb =
      '${platformTools.path}${Platform.pathSeparator}'
      '${Platform.isWindows ? 'adb.exe' : 'adb'}';
  try {
    final result = await Process.run(adb, ['devices']);
    return [
      for (final line in (result.stdout as String).split('\n').skip(1))
        if (line.trim().endsWith('\tdevice')) line.split('\t').first.trim(),
    ];
  } on ProcessException {
    return const [];
  }
}
