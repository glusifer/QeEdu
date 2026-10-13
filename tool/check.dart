// Local quality gate. There is no hosted CI: run this before every push.
//
//   dart run tool/check.dart            # format, analyze, unit/widget tests
//   dart run tool/check.dart --device   # ...plus Patrol tests on the
//                                        # connected Android device
//
// Golden images are rendered on Windows (the reference machine), so the
// `golden` tag is skipped on other hosts where font rasterisation differs.
// The `perf` harnesses are opt-in: `flutter test -t perf`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _appId = 'com.qualityedify.qe_edu';

Future<void> main(List<String> args) async {
  final withDevice = args.contains('--device');
  final env = <String, String>{
    // Patrol CLI collects usage analytics unless told not to.
    'PATROL_ANALYTICS_ENABLED': 'false',
  };
  final patrolArgs = ['pub', 'global', 'run', 'patrol_cli:main', 'test'];
  String? adbExe;
  String? serial;
  if (withDevice) {
    final adb = _platformTools();
    if (adb != null) {
      // Patrol shells out to `adb`; make it findable without a PATH change.
      final sep = Platform.isWindows ? ';' : ':';
      env['PATH'] = '${adb.path}$sep${Platform.environment['PATH'] ?? ''}';
      // With exactly one Android device attached, pick it so Patrol doesn't
      // prompt (desktop browsers also show up as Flutter devices).
      adbExe = _adbExe(adb);
      final serials = await _adbSerials(adbExe);
      if (serials.length == 1) {
        serial = serials.single;
        patrolArgs.addAll(['--device', serial]);
      }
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
    final guard = identical(stepArgs, patrolArgs) && serial != null
        ? await _XiaomiGuard.startIfNeeded(adbExe!, serial)
        : null;
    final process = await Process.start(
      exe,
      stepArgs,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
      environment: env,
    );
    final code = await process.exitCode;
    guard?.stop();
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

String _adbExe(Directory platformTools) =>
    '${platformTools.path}${Platform.pathSeparator}'
    '${Platform.isWindows ? 'adb.exe' : 'adb'}';

/// Serials of Android devices that are attached and authorised.
Future<List<String>> _adbSerials(String adb) async {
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

/// Xiaomi (MIUI/HyperOS) blocks the test runner from opening the app's
/// activity ("open new windows while running in background", app op 10021).
/// The grant is lost on every reinstall and data clear, so while Patrol runs
/// keep re-granting it, and relaunch the activity if a launch was denied
/// (otherwise Patrol waits for the app indefinitely).
class _XiaomiGuard {
  _XiaomiGuard(this._adb, this._serial);

  final String _adb;
  final String _serial;
  var _running = true;
  Process? _logcat;

  static Future<_XiaomiGuard?> startIfNeeded(String adb, String serial) async {
    final props = await Process.run(adb, [
      '-s',
      serial,
      'shell',
      'getprop ro.miui.ui.version.name; getprop ro.mi.os.version.name',
    ]);
    if ((props.stdout as String).trim().isEmpty) return null;
    stdout.writeln('Xiaomi device: auto-granting background activity starts.');
    return _XiaomiGuard(adb, serial).._start();
  }

  Future<void> _start() async {
    await _shell(['logcat', '-c'], viaShell: false);
    _logcat = await Process.start(_adb, ['-s', _serial, 'logcat']);
    _logcat!.stderr.drain<void>();
    _logcat!.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .where((l) => l.contains('Permission Denied Activity'))
        .where((l) => l.contains(_appId))
        .listen((_) async {
          await _grant();
          await _shell(['am', 'start', '-n', '$_appId/.MainActivity']);
        });
    while (_running) {
      await _grant();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> _grant() => _shell(['appops', 'set', _appId, '10021', 'allow']);

  Future<void> _shell(List<String> args, {bool viaShell = true}) async {
    try {
      await Process.run(_adb, ['-s', _serial, if (viaShell) 'shell', ...args]);
    } on ProcessException {
      // Device unplugged mid-run; Patrol reports that itself.
    }
  }

  void stop() {
    _running = false;
    _logcat?.kill();
  }
}
