import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/study_data_changes.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';

class HomeState {
  final int streakCurrent;
  final bool hasArmedFreeze;
  final int reviewsDoneToday;
  final int dailyGoal;
  final int xpEarnedToday;
  final int dueNowCount;

  /// New questions still allowed today, not every unseen one.
  final int newAvailableCount;
  final int weakCount;
  final bool freezeConsumed;
  final int? activeSessionId;
  final String? activeSessionMode;
  final bool isLoading;
  final bool hasAnyPacks;

  /// Set when loading failed; the screen shows a retry view.
  final Object? error;

  const HomeState({
    this.streakCurrent = 0,
    this.hasArmedFreeze = false,
    this.reviewsDoneToday = 0,
    this.dailyGoal = 20,
    this.xpEarnedToday = 0,
    this.dueNowCount = 0,
    this.newAvailableCount = 0,
    this.weakCount = 0,
    this.freezeConsumed = false,
    this.activeSessionId,
    this.activeSessionMode,
    this.isLoading = true,
    this.hasAnyPacks = true,
    this.error,
  });

  HomeState copyWith({
    int? streakCurrent,
    bool? hasArmedFreeze,
    int? reviewsDoneToday,
    int? dailyGoal,
    int? xpEarnedToday,
    int? dueNowCount,
    int? newAvailableCount,
    int? weakCount,
    bool? freezeConsumed,
    int? activeSessionId,
    String? activeSessionMode,
    bool? isLoading,
    bool? hasAnyPacks,
  }) {
    return HomeState(
      streakCurrent: streakCurrent ?? this.streakCurrent,
      hasArmedFreeze: hasArmedFreeze ?? this.hasArmedFreeze,
      reviewsDoneToday: reviewsDoneToday ?? this.reviewsDoneToday,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      xpEarnedToday: xpEarnedToday ?? this.xpEarnedToday,
      dueNowCount: dueNowCount ?? this.dueNowCount,
      newAvailableCount: newAvailableCount ?? this.newAvailableCount,
      weakCount: weakCount ?? this.weakCount,
      freezeConsumed: freezeConsumed ?? this.freezeConsumed,
      activeSessionId: activeSessionId ?? this.activeSessionId,
      activeSessionMode: activeSessionMode ?? this.activeSessionMode,
      isLoading: isLoading ?? this.isLoading,
      hasAnyPacks: hasAnyPacks ?? this.hasAnyPacks,
    );
  }
}

class HomeStateNotifier extends StateNotifier<HomeState> {
  final QeDatabase db;
  final int dailyGoalSetting;
  final int dailyNewLimit;
  final Clock clock;

  HomeStateNotifier(
    this.db,
    this.dailyGoalSetting,
    this.dailyNewLimit,
    this.clock,
  ) : super(HomeState(dailyGoal: dailyGoalSetting)) {
    _init();
  }

  Future<void> _init() async {
    try {
      final now = clock.now();
      await db.learningDao.abandonStaleSessions(
        now.subtract(const Duration(hours: 12)).millisecondsSinceEpoch,
        now.millisecondsSinceEpoch,
      );
      await _load();
    } catch (e) {
      _fail(e);
    }
  }

  /// Counts the loads, so that a slow older one can't replace the numbers of
  /// a newer one.
  int _lastLoad = 0;

  Future<void> _load() async {
    final load = ++_lastLoad;
    final now = clock.now();

    final todayStr = dateKey(now);
    final endOfTodayMs = logicalDayEnd(now).millisecondsSinceEpoch;

    final activeSession = await db.learningDao.getActiveSession();

    // Daily Stats
    final dailyRow = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.equals(todayStr))).getSingleOrNull();
    final reviewsDone = dailyRow?.reviewsDone ?? 0;
    final xpEarned = dailyRow?.xpEarned ?? 0;

    // Meta stats (streak)
    final streakRow = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
    final streakCurrent = int.tryParse(streakRow?.value ?? '0') ?? 0;

    final freezeRow = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('freeze_count'))).getSingleOrNull();
    final freezesOwned = int.tryParse(freezeRow?.value ?? '0') ?? 0;

    // Counts
    final dueCount = await db.learningDao.getDueCount(endOfTodayMs);
    final newCount = await db.learningDao.getNewLeftToday(
      dailyNewLimit,
      logicalDayStart(now).millisecondsSinceEpoch,
    );
    final weakCount = await db.learningDao.getWeakCount();

    // Check yesterday's freeze consumed
    final today = logicalDayStart(now);
    final yesterdayStr = calendarDateKey(
      DateTime(today.year, today.month, today.day - 1),
    );
    final yesterdayRow = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.equals(yesterdayStr))).getSingleOrNull();
    final freezeConsumed = yesterdayRow?.freezeConsumed ?? false;

    final existingPacks = await (db.select(db.packsDao.packs)..limit(1)).get();
    final hasAnyPacks = existingPacks.isNotEmpty;

    if (!mounted || load != _lastLoad) return;

    // A fresh state, not copyWith: fields such as activeSessionId must be
    // able to go back to null once the session ends.
    state = HomeState(
      dailyGoal: dailyGoalSetting,
      streakCurrent: streakCurrent,
      hasArmedFreeze: freezesOwned > 0 && !(dailyRow?.goalMet ?? false),
      reviewsDoneToday: reviewsDone,
      xpEarnedToday: xpEarned,
      dueNowCount: dueCount,
      newAvailableCount: newCount,
      weakCount: weakCount,
      freezeConsumed: freezeConsumed,
      activeSessionId: activeSession?.id,
      activeSessionMode: activeSession?.mode,
      isLoading: false,
      hasAnyPacks: hasAnyPacks,
    );
  }

  /// Reloads after study data changed; keeps showing the current numbers
  /// meanwhile instead of a spinner.
  Future<void> refresh() async {
    try {
      await _load();
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) {
    if (!mounted) return;
    state = HomeState(dailyGoal: dailyGoalSetting, isLoading: false, error: e);
  }

  /// Retry from the error view.
  Future<void> retry() async {
    state = HomeState(dailyGoal: dailyGoalSetting);
    await _init();
  }
}

/// The settings Home depends on. Other settings must not reload it.
final _homeSettingsProvider = Provider((ref) {
  ref.watch(settingsRevisionProvider);
  final settings = ref.watch(settingsServiceProvider);
  return (dailyGoal: settings.dailyGoal, dailyNewLimit: settings.dailyNewLimit);
});

final homeStateProvider = StateNotifierProvider<HomeStateNotifier, HomeState>((
  ref,
) {
  final settings = ref.watch(_homeSettingsProvider);
  final db = ref.watch(dbProvider);
  final clock = ref.watch(clockProvider);

  final notifier = HomeStateNotifier(
    db,
    settings.dailyGoal,
    settings.dailyNewLimit,
    clock,
  );
  ref.listen(studyDataChangesProvider, (_, _) => notifier.refresh());
  return notifier;
});
