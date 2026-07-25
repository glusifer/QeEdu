import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

/// Runtime [SrsConfig] built from user settings (plan §6.10 ⚙ tunables).
///
/// Fixed algorithm constants keep their §13.1 defaults; only the
/// user-tunable items are read from [SettingsService]. Rebuilds when the
/// settings screen bumps [settingsRevisionProvider].
final srsConfigProvider = Provider<SrsConfig>((ref) {
  ref.watch(settingsRevisionProvider);
  final s = ref.watch(settingsServiceProvider);

  final hSec = s.hesitationThresholdSec;
  var fSec = s.fastThresholdSec;
  if (fSec >= hSec) {
    fSec = hSec > 1 ? hSec - 1 : 1;
  }
  assert(
    fSec < hSec,
    'fastThresholdSec must be strictly less than hesitationThresholdSec',
  );

  return SrsConfig(
    dailyGoalReviews: s.dailyGoal,
    dailyNewLimit: s.dailyNewLimit,
    sessionSize: s.sessionSize,
    hesitationThresholdMs: hSec * 1000,
    fastThresholdMs: fSec * 1000,
    maxIntervalDays: s.maxIntervalDays,
    weakInjectionPct: (s.weakInjectionPct * 100).round(),
  );
});

/// Whether the Gentle learning-steps preset is active (plan §6.10.2).
final gentleStepsProvider = Provider<bool>((ref) {
  ref.watch(settingsRevisionProvider);
  return ref.watch(settingsServiceProvider).gentleSteps;
});
