import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/study_db.dart';

/// Learning settings reach the study engine without an app restart (audit
/// C-03). Goes through the providers the app uses.
void main() {
  late QeDatabase db;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'daily_new_limit': 50});
    db = memoryDb();
    container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// Opens a session the way the screen does and returns its question ids.
  Future<List<int>> openSession(SessionArgs args) async {
    final sub = container.listen(sessionStateProvider(args), (_, _) {});
    for (var i = 0; i < 200; i++) {
      if (sub.read().status != SessionStatus.loading) break;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    final ids = [for (final question in sub.read().queue) question.id];
    sub.close();
    await container.pump();
    return ids;
  }

  Future<void> change(
    Future<void> Function(ProviderContainer container) write,
  ) async {
    await write(container);
    container.read(settingsRevisionProvider.notifier).bump();
  }

  test('a new session size applies to the next session', () async {
    await seedPack(db, chapters: {'T': 30});
    expect(await openSession(const SessionArgs()), hasLength(20));

    await change((c) => c.read(settingsServiceProvider).setSessionSize(5));
    expect(await openSession(const SessionArgs()), hasLength(5));
  });

  test('a new daily goal applies to the streak', () async {
    expect(container.read(streakEngineProvider).config.dailyGoalReviews, 20);
    await container.read(dailyGoalProvider.notifier).updateGoal(50);
    expect(container.read(streakEngineProvider).config.dailyGoalReviews, 50);
  });

  test('a running session is not restarted by a settings change', () async {
    await seedPack(db, chapters: {'T': 30});
    container.listen(sessionStateProvider(const SessionArgs()), (_, _) {});
    final notifier = container.read(
      sessionStateProvider(const SessionArgs()).notifier,
    );

    await change((c) => c.read(settingsServiceProvider).setSessionSize(5));
    await container.pump();

    expect(
      container.read(sessionStateProvider(const SessionArgs()).notifier),
      same(notifier),
    );
  });

  test('weak practice from a chapter keeps to it (C-11)', () async {
    await seedPack(db, chapters: {'A': 1, 'B': 1}, state: weakReview);

    expect(await openSession(const SessionArgs(mode: 'weak', topicId: 2)), [2]);
  });
}
