import 'dart:async';
import 'dart:ui';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

class _CountingStats extends StatsRepository {
  _CountingStats(QeDatabase db) : super(db, const SystemClock());

  int loads = 0;

  /// Holds up the next load until it completes.
  Completer<void>? hold;

  @override
  Future<int> getLifetimeReviews() async {
    loads++;
    final answer = await super.getLifetimeReviews();
    final waitFor = hold;
    hold = null;
    await waitFor?.future;
    return answer;
  }
}

class _MovableClock implements Clock {
  _MovableClock(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

void main() {
  group('statistics', () {
    late QeDatabase db;
    late _CountingStats stats;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = memoryDb();
      stats = _CountingStats(db);
      container = ProviderContainer(
        overrides: [
          dbProvider.overrideWithValue(db),
          statsRepositoryProvider.overrideWithValue(stats),
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
      );
      await seedPack(db, chapters: {'T': 5});
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 250));

    Future<void> recordReview() => db.learningDao.recordAnswerStats(
      dateKey: dateKey(DateTime.now()),
      isCorrect: true,
      wasNew: false,
      responseMs: 1000,
      xpEarned: 10,
    );

    int lifetime() => container.read(statsDashboardProvider).lifetimeReviews;

    test('several writes in a row cause one reload (C-27)', () async {
      container.listen(statsDashboardProvider, (_, _) {});
      await settle();
      stats.loads = 0;
      for (var i = 0; i < 5; i++) {
        await recordReview();
      }
      await settle();
      expect(stats.loads, 1);
      expect(lifetime(), 5);
    });

    test('nothing reloads behind a session, only after it (C-27)', () async {
      container.listen(statsDashboardProvider, (_, _) {});
      final session = container.listen(
        sessionStateProvider(const SessionArgs(includeNew: true)),
        (_, _) {},
      );
      await settle();
      stats.loads = 0;
      await recordReview();
      await settle();
      expect(stats.loads, 0);

      session.close();
      await settle();
      expect(stats.loads, 1);
      expect(lifetime(), 1);
    });

    test('a slow old load cannot replace newer numbers (G-12)', () async {
      container.listen(statsDashboardProvider, (_, _) {});
      await settle();
      final slow = stats.hold = Completer<void>();
      final old = container.read(statsDashboardProvider.notifier).refresh();
      await settle();
      await recordReview();
      await settle();
      expect(lifetime(), 1);
      slow.complete();
      await old;
      expect(lifetime(), 1);
    });

    test('Home ignores settings it does not show (C-27)', () async {
      container.listen(homeStateProvider, (_, _) {});
      await settle();
      final before = container.read(homeStateProvider.notifier);
      container.read(settingsRevisionProvider.notifier).bump();
      expect(container.read(homeStateProvider.notifier), same(before));

      await container.read(settingsServiceProvider).setDailyGoal(33);
      container.read(settingsRevisionProvider.notifier).bump();
      expect(container.read(homeStateProvider).dailyGoal, 33);
      await settle();
    });
  });

  Future<void> leaveAndReturn(
    WidgetTester tester, {
    void Function()? away,
  }) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    away?.call();
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settleDb(tester);
  }

  testWidgets('a new day shows when the app is opened again', (tester) async {
    final clock = _MovableClock(DateTime(2026, 3, 10, 20));
    final db = memoryDb();
    await tester.runAsync(() async {
      await seedPack(db);
      await db
          .into(db.dailyStats)
          .insert(
            DailyStatsCompanion.insert(
              dateKey: '2026-03-10',
              reviewsDone: const Value(7),
            ),
          );
    });
    final container = await pumpWholeApp(tester, db, clock: clock);
    expect(container.read(homeStateProvider).reviewsDoneToday, 7);

    await leaveAndReturn(
      tester,
      away: () => clock.time = DateTime(2026, 3, 11, 9),
    );
    expect(container.read(homeStateProvider).reviewsDoneToday, 0);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('reminders are planned once at each start and exit (G-15)', (
    tester,
  ) async {
    final notifications = SilentNotifications();
    final db = memoryDb();
    await pumpWholeApp(tester, db, notifications: notifications);
    expect(notifications.schedules, 1);
    await leaveAndReturn(tester);
    // Once on leaving, once on return.
    expect(notifications.schedules, 3);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
