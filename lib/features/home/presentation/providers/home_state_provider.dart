import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:intl/intl.dart';

class HomeState {
  final int streakCurrent;
  final bool hasArmedFreeze;
  final int reviewsDoneToday;
  final int dailyGoal;
  final int xpEarnedToday;
  final int dueNowCount;
  final int newAvailableCount;
  final int weakCount;
  final bool isLoading;

  const HomeState({
    this.streakCurrent = 0,
    this.hasArmedFreeze = false,
    this.reviewsDoneToday = 0,
    this.dailyGoal = 20,
    this.xpEarnedToday = 0,
    this.dueNowCount = 0,
    this.newAvailableCount = 0,
    this.weakCount = 0,
    this.isLoading = true,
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
    bool? isLoading,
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
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeStateNotifier extends StateNotifier<HomeState> {
  final QeDatabase db;
  final int dailyGoalSetting;

  HomeStateNotifier(this.db, this.dailyGoalSetting) : super(HomeState(dailyGoal: dailyGoalSetting)) {
    _init();
  }

  Future<void> _init() async {
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final endOfTodayMs = DateTime(now.year, now.month, now.day, 23, 59, 59, 999).millisecondsSinceEpoch;

    // Daily Stats
    final dailyRow = await (db.select(db.dailyStats)..where((t) => t.dateKey.equals(todayStr))).getSingleOrNull();
    final reviewsDone = dailyRow?.reviewsDone ?? 0;
    final xpEarned = dailyRow?.xpEarned ?? 0;

    // Meta stats (streak)
    final streakRow = await (db.select(db.appMeta)..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
    final streakCurrent = int.tryParse(streakRow?.value ?? '0') ?? 0;

    final freezeRow = await (db.select(db.appMeta)..where((t) => t.key.equals('freezes_owned'))).getSingleOrNull();
    final freezesOwned = int.tryParse(freezeRow?.value ?? '0') ?? 0;

    // Counts
    final dueCount = await db.learningDao.getDueCount(endOfTodayMs);
    final newCount = await db.learningDao.getNewCount();
    final weakCount = await db.learningDao.getWeakCount();

    state = state.copyWith(
      streakCurrent: streakCurrent,
      hasArmedFreeze: freezesOwned > 0 && !(dailyRow?.goalMet ?? false),
      reviewsDoneToday: reviewsDone,
      xpEarnedToday: xpEarned,
      dueNowCount: dueCount,
      newAvailableCount: newCount,
      weakCount: weakCount,
      isLoading: false,
    );
  }
}

final homeStateProvider = StateNotifierProvider<HomeStateNotifier, HomeState>((ref) {
  final db = ref.watch(dbProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final dailyGoal = prefs.getInt('dailyGoalReviews') ?? 20;

  return HomeStateNotifier(db, dailyGoal);
});
