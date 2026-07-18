import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/learning/data/learning_providers.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';

final flutterLocalNotificationsProvider = Provider<FlutterLocalNotificationsPlugin>((ref) {
  return FlutterLocalNotificationsPlugin();
});

final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  final plugin = ref.watch(flutterLocalNotificationsProvider);
  final settings = ref.watch(settingsServiceProvider);
  final db = ref.watch(dbProvider);
  final learningDao = ref.watch(learningDaoProvider);
  return NotificationEngine(plugin, settings, db, learningDao);
});
