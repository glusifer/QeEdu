import 'package:qe_edu/core/utils/clock.dart';

/// Goldens must not depend on when they run: Home's greeting follows the
/// clock. Pinned to the time the reference goldens were generated, which
/// renders "Good afternoon".
final goldenClockOverride = clockProvider.overrideWithValue(
  _FixedClock(DateTime(2026, 10, 13, 12, 52)),
);

class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;

  @override
  DateTime now() => _now;
}
