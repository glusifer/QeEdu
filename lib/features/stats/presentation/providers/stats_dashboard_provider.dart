import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

/// Provider for the stats repository.
final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  final db = ref.watch(dbProvider);
  return StatsRepository(db);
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
  });
}

class StatsDashboardNotifier extends StateNotifier<StatsDashboardState> {
  final StatsRepository repo;

  StatsDashboardNotifier(this.repo) : super(const StatsDashboardState()) {
    _load();
  }

  Future<void> _load() async {
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final results = await Future.wait([
      repo.getReviewsToday(todayKey),          // 0
      repo.getLifetimeReviews(),               // 1
      repo.getAccuracy(7),                     // 2
      repo.getAccuracy(30),                    // 3
      repo.getStreakCurrent(),                  // 4
      repo.getStreakBest(),                     // 5
      repo.getTimeStudiedMs(7),                // 6
      repo.getMasteredCount(),                 // 7
      repo.getWeakCount(),                     // 8
      repo.getXpToday(todayKey),               // 9
      repo.getLifetimeXp(),                    // 10
      repo.getActivityData(14),                // 11
      repo.getDueForecast(14),                 // 12
    ]);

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
  return StatsDashboardNotifier(repo);
});
