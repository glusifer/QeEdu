import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';

final flutterLocalNotificationsProvider =
    Provider<FlutterLocalNotificationsPlugin>((ref) {
      return FlutterLocalNotificationsPlugin();
    });

final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  final plugin = ref.watch(flutterLocalNotificationsProvider);
  final settings = ref.watch(settingsServiceProvider);
  final db = ref.watch(dbProvider);
  return NotificationEngine(
    plugin,
    settings,
    db,
    db.learningDao,
    ref.watch(clockProvider),
  );
});

/// Whether reminders come at the exact minute, see
/// [NotificationEngine.canBeOnTime].
final remindersOnTimeProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(notificationEngineProvider).canBeOnTime(),
);
