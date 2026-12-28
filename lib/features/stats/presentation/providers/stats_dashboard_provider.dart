import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/study_data_changes.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

/// Provider for the stats repository.
final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  final db = ref.watch(dbProvider);
  return StatsRepository(db, ref.watch(clockProvider));
});

/// Dashboard state for S-40.
class StatsDashboardState {
  final int reviewsToday;
  final int lifetimeReviews;
  final double? accuracy7d;
  final double? accuracy30d;
  final int streakCurrent;
  final int streakBest;
  final int timeStudied7dMs;
  final int masteredCount;
  final int weakCount;
  final int xpToday;
  final int lifetimeXp;
  final List<DailyStatSummary> activityData;
  final List<ForecastDay> forecastData;
  final bool isLoading;

  /// Set when loading failed; the screens show a retry view.
  final Object? error;

  const StatsDashboardState({
    this.reviewsToday = 0,
    this.lifetimeReviews = 0,
    this.accuracy7d,
    this.accuracy30d,
    this.streakCurrent = 0,
    this.streakBest = 0,
    this.timeStudied7dMs = 0,
    this.masteredCount = 0,
    this.weakCount = 0,
    this.xpToday = 0,
    this.lifetimeXp = 0,
    this.activityData = const [],
    this.forecastData = const [],
    this.isLoading = true,
    this.error,
  });
}

class StatsDashboardNotifier extends StateNotifier<StatsDashboardState> {
  final StatsRepository repo;
  final Clock clock;

  StatsDashboardNotifier(this.repo, this.clock)
    : super(const StatsDashboardState()) {
    refresh();
  }

  /// Reloads; the current numbers stay on screen until the new ones arrive.
  Future<void> refresh() async {
    try {
      await _load();
    } catch (e) {
      if (mounted) {
        state = StatsDashboardState(isLoading: false, error: e);
      }
    }
  }

  /// Retry from the error view.
  Future<void> retry() async {
    state = const StatsDashboardState();
    await refresh();
  }

  /// Counts the loads, so that a slow older one can't replace the numbers of
  /// a newer one.
  int _lastLoad = 0;

  Future<void> _load() async {
    final load = ++_lastLoad;
    final todayKey = dateKey(clock.now());

    final results = await Future.wait([
      repo.getReviewsToday(todayKey), // 0
      repo.getLifetimeReviews(), // 1
      repo.getAccuracy(7), // 2
      repo.getAccuracy(30), // 3
      repo.getStreakCurrent(), // 4
      repo.getStreakBest(), // 5
      repo.getTimeStudiedMs(7), // 6
      repo.getMasteredCount(), // 7
      repo.getWeakCount(), // 8
      repo.getXpToday(todayKey), // 9
      repo.getLifetimeXp(), // 10
      repo.getActivityData(14), // 11
      repo.getDueForecast(14), // 12
    ]);

    if (!mounted || load != _lastLoad) return;
    state = StatsDashboardState(
      reviewsToday: results[0] as int,
      lifetimeReviews: results[1] as int,
      accuracy7d: results[2] as double?,
      accuracy30d: results[3] as double?,
      streakCurrent: results[4] as int,
      streakBest: results[5] as int,
      timeStudied7dMs: results[6] as int,
      masteredCount: results[7] as int,
      weakCount: results[8] as int,
      xpToday: results[9] as int,
      lifetimeXp: results[10] as int,
      activityData: results[11] as List<DailyStatSummary>,
      forecastData: results[12] as List<ForecastDay>,
      isLoading: false,
    );
  }
}

final statsDashboardProvider =
    StateNotifierProvider<StatsDashboardNotifier, StatsDashboardState>((ref) {
      final repo = ref.watch(statsRepositoryProvider);
      final notifier = StatsDashboardNotifier(repo, ref.watch(clockProvider));
      ref.listen(studyDataChangesProvider, (_, _) => notifier.refresh());
      return notifier;
    });
