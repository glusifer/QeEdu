import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the current date and time.
/// Used to enable dependency injection of time for testing.
abstract class Clock {
  DateTime now();
}

/// A default clock that uses the system time.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// The provider for the Clock instance.
final clockProvider = Provider<Clock>((ref) {
  return const SystemClock();
});
