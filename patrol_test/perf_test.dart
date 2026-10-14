import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:patrol/patrol.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/features/search/data/search_repository.dart';
import 'package:qe_edu/main.dart' as app;

/// Phase 4 performance check on a real phone with a 50,000-question
/// database (budgets: docs/performance.md). Skipped unless built with
/// `--dart-define=QE_PERF=true`, so the normal device gate stays fast:
///
///   set QE_TEST_BUILD_TYPE=profile   (Windows; export on Linux/macOS)
///   dart pub global run patrol_cli:main test --profile \
///     -t patrol_test/perf_test.dart --dart-define=QE_PERF=true
///
/// QE_TEST_BUILD_TYPE switches the Android test APK to profile mode
/// (android/app/build.gradle.kts). Results are printed as `QE_PERF
/// key=value` lines in logcat (`adb logcat -s flutter`).
const _enabled = bool.fromEnvironment('QE_PERF');
const _questions = 50000;
const _due = 2000;

void _report(String key, Object value) {
  // ignore: avoid_print
  print('QE_PERF $key=$value');
}

double _median(List<int> xs) {
  final s = [...xs]..sort();
  return s.length.isOdd
      ? s[s.length ~/ 2].toDouble()
      : (s[s.length ~/ 2 - 1] + s[s.length ~/ 2]) / 2;
}

Future<void> _seed(QeDatabase db) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final packId = await db
      .into(db.packs)
      .insert(
        PacksCompanion.insert(
          packUid: 'perf-50k',
          title: 'Performance 50k',
          schemaVersion: 2,
          questionCount: _questions,
          importedAt: now,
          updatedAt: now,
        ),
      );
  final topicIds = <int>[];
  for (var t = 0; t < 20; t++) {
    topicIds.add(
      await db
          .into(db.topics)
          .insert(
            TopicsCompanion.insert(
              packId: packId,
              name: 'Chapter ${t + 1}',
              sortOrder: t,
            ),
          ),
    );
  }
  const chunk = 5000;
  for (var start = 0; start < _questions; start += chunk) {
    await db.batch((b) {
      b.insertAll(db.questions, [
        for (var i = start; i < start + chunk; i++)
          QuestionsCompanion.insert(
            packId: packId,
            topicId: topicIds[i % topicIds.length],
            questionUid: 'q$i',
            contentHash: 'h$i',
            qtype: 'single',
            stem:
                'Item $i: what is the corrosion allowance for pressure '
                'vessel shell number ${i % 997}?',
            optionsJson: jsonEncode([
              '${i % 7} mm',
              '${i % 7 + 1} mm',
              '${i % 7 + 2} mm',
              '${i % 7 + 3} mm',
            ]),
            correctJson: jsonEncode([0]),
            explanation: Value(
              'Explanation $i: inspection code clause ${i % 311} sets the '
              'allowance for this vessel class.',
            ),
          ),
      ]);
    });
  }
  await db.batch((b) {
    b.insertAll(db.reviewStates, [
      for (var id = 1; id <= _due; id++)
        ReviewStatesCompanion.insert(
          questionId: Value(id),
          srsState: 'review',
          dueAt: Value(now - 60000),
        ),
    ]);
  });
}

void main() {
  patrolTest('50k-question corpus stays within budget', skip: !_enabled, (
    $,
  ) async {
    // 1. Seed the database the app will open.
    final seedClock = Stopwatch()..start();
    final db = QeDatabase();
    await _seed(db);
    _report('seed_ms', seedClock.elapsedMilliseconds);
    // Seeding runs in the app process too; this separates its peak from the
    // app's own.
    _report(
      'max_rss_after_seed_mb',
      (ProcessInfo.maxRss / 1e6).toStringAsFixed(0),
    );

    // 2. Search latency straight on the repository (budget < 200 ms).
    final search = SearchRepository(db);
    for (final query in ['corrosion', 'pressure vessel', 'clause 17', 'insp']) {
      final times = <int>[];
      var hits = 0;
      for (var run = 0; run < 5; run++) {
        final sw = Stopwatch()..start();
        hits = (await search.search(query)).length;
        times.add(sw.elapsedMilliseconds);
      }
      _report('search_ms[$query]', '${_median(times)} (hits $hits)');
    }
    await db.close();

    final docs = await getApplicationDocumentsDirectory();
    _report(
      'db_mb',
      (File(p.join(docs.path, qeDatabaseFileName)).lengthSync() / 1e6)
          .toStringAsFixed(1),
    );

    // 3. App start to an interactive Home on the 50k database.
    final frames = <FrameTiming>[];
    void collect(List<FrameTiming> t) => frames.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(collect);

    final testOnError = FlutterError.onError;
    final startClock = Stopwatch()..start();
    app.main();
    FlutterError.onError = testOnError;
    await $(
      'Start daily session',
    ).waitUntilVisible(timeout: const Duration(seconds: 30));
    _report('start_to_home_ms', startClock.elapsedMilliseconds);

    // 4. Frame times while answering questions (budget: none > 16 ms).
    frames.clear();
    await $('Start daily session').tap();
    var answered = 0;
    for (; answered < 15; answered++) {
      await $(QeOptionTile).first.waitUntilVisible();
      await $(QeOptionTile).first.tap();
      await $('Next').waitUntilVisible();
      await $('Next').tap();
    }
    await $.pump(const Duration(milliseconds: 500));
    SchedulerBinding.instance.removeTimingsCallback(collect);

    final build = frames.map((f) => f.buildDuration.inMicroseconds).toList();
    final raster = frames.map((f) => f.rasterDuration.inMicroseconds).toList();
    final total = frames.map((f) => f.totalSpan.inMicroseconds).toList();
    int worst(List<int> xs) => xs.isEmpty ? 0 : (xs..sort()).last;
    _report('answered', answered);
    _report('frames', frames.length);
    _report('build_worst_ms', (worst(build) / 1000).toStringAsFixed(1));
    _report('raster_worst_ms', (worst(raster) / 1000).toStringAsFixed(1));
    _report('build_over_16ms', build.where((us) => us > 16000).length);
    _report('raster_over_16ms', raster.where((us) => us > 16000).length);
    _report('total_span_median_ms', (_median(total) / 1000).toStringAsFixed(1));

    // 5. Memory (budget: peak RSS <= 400 MB).
    _report('rss_mb', (ProcessInfo.currentRss / 1e6).toStringAsFixed(0));
    _report('max_rss_mb', (ProcessInfo.maxRss / 1e6).toStringAsFixed(0));
  });
}
