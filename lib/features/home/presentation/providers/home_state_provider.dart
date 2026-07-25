import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

class HomeState {
  final int streakCurrent;
  final bool hasArmedFreeze;
  final int reviewsDoneToday;
  final int dailyGoal;
  final int xpEarnedToday;
  final int dueNowCount;
  final int newAvailableCount;
  final int weakCount;
  final bool freezeConsumed;
  final int? activeSessionId;
  final String? activeSessionMode;
  final bool isLoading;
  final bool hasAnyPacks;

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
  final Clock clock;

  HomeStateNotifier(this.db, this.dailyGoalSetting, this.clock)
    : super(HomeState(dailyGoal: dailyGoalSetting)) {
    _init();
  }

  Future<void> _init() async {
    final now = clock.now();
    final twelveHoursAgo = now
        .subtract(const Duration(hours: 12))
        .millisecondsSinceEpoch;
    await db.learningDao.abandonStaleSessions(
      twelveHoursAgo,
      now.millisecondsSinceEpoch,
    );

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
    final newCount = await db.learningDao.getNewCount();
    final weakCount = await db.learningDao.getWeakCount();

    // Check yesterday's freeze consumed
    final yesterday = logicalDayStart(now).subtract(const Duration(days: 1));
    final yesterdayStr = dateKey(yesterday);
    final yesterdayRow = await (db.select(
      db.dailyStats,
    )..where((t) => t.dateKey.equals(yesterdayStr))).getSingleOrNull();
    final freezeConsumed = yesterdayRow?.freezeConsumed ?? false;

    final existingPacks = await (db.select(db.packsDao.packs)..limit(1)).get();
    final hasAnyPacks = existingPacks.isNotEmpty;

    if (!mounted) return;

    state = state.copyWith(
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

  Future<void> refresh() => _init();
}

final homeStateProvider = StateNotifierProvider<HomeStateNotifier, HomeState>((
  ref,
) {
  ref.watch(settingsRevisionProvider);
  ref.watch(packsStreamProvider);
  final settings = ref.watch(settingsServiceProvider);
  final db = ref.watch(dbProvider);
  final clock = ref.watch(clockProvider);

  return HomeStateNotifier(db, settings.dailyGoal, clock);
});
