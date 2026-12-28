import 'dart:io';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:qe_edu/core/db/daos/learning_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/notifications/domain/notification_planner.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationEngine {
  final FlutterLocalNotificationsPlugin _plugin;
  final SettingsService _settings;
  final QeDatabase _db;
  final LearningDao _learningDao;
  final Clock clock;
  final Locale Function() _locale;

  /// [locale] supplies the language for notification copy; it defaults to
  /// the device locale, which is also what the app UI follows (F-27).
  NotificationEngine(
    this._plugin,
    this._settings,
    this._db,
    this._learningDao,
    this.clock, {
    Locale Function()? locale,
  }) : _locale = locale ?? _deviceLocale;

  static Locale _deviceLocale() => PlatformDispatcher.instance.locale;

  /// Localizations for [locale]: the supported language with the same
  /// language code, else English.
  static AppLocalizations localizationsFor(Locale locale) {
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
    return lookupAppLocalizations(
      supported ? Locale(locale.languageCode) : const Locale('en'),
    );
  }

  static Future<void>? _timezonesReady;

  /// Loads the time-zone database and the device zone, once. Scheduling
  /// awaits it, so a schedule made right after launch can't run before the
  /// zone is known (audit F-18).
  static Future<void> initializeTimezones() =>
      _timezonesReady ??= _initializeTimezones();

  static Future<void> _initializeTimezones() async {
    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      // Fallback to UTC if timezone detection fails
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> init(Future<void> Function(String payload) onDeepLink) async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        if (details.payload != null) {
          await onDeepLink(details.payload!);
        }
      },
    );
  }

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final plugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final result = await plugin?.requestNotificationsPermission();
      return result ?? false;
    }
    return false;
  }

  Future<void> scheduleAllEnabled() async {
    await initializeTimezones();
    await _plugin.cancelAll();

    if (!_settings.notificationsEnabled) return;

    // Resolved at schedule time, so a language change applies on the next
    // reschedule.
    final l10n = localizationsFor(_locale());

    // N-1 Daily Reminder
    await _scheduleDailyReminder(l10n);

    // N-2 Streak At Risk
    if (_settings.streakAtRiskEnabled) {
      await _scheduleStreakAtRisk(l10n);
    }

    // N-3 Weekly Summary
    if (_settings.weeklySummaryEnabled) {
      await _scheduleWeeklySummary(l10n);
    }
  }

  Future<void> _scheduleDailyReminder(AppLocalizations l10n) async {
    final nowMs = clock.now().millisecondsSinceEpoch;

    final dueLearning = await _learningDao.getDueLearningCards(nowMs, 500);
    final dueReview = await _learningDao.getDueReviewCards(nowMs, 500);
    final dueCount = dueLearning.length + dueReview.length;

    final startOfTodayMs = clock
        .now()
        .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)
        .millisecondsSinceEpoch;
    final newSeenToday = await _learningDao.getNewSeenToday(startOfTodayMs);
    final remainingNew = _settings.dailyNewLimit - newSeenToday;

    final newAvailable = remainingNew > 0
        ? await _learningDao.getNewCards(remainingNew)
        : <Question>[];

    final weakCount = await _db
        .customSelect(
          'SELECT COUNT(*) FROM questions WHERE is_active = 1 AND id IN (SELECT question_id FROM review_states WHERE is_weak = 1 AND due_at <= $nowMs)',
        )
        .get()
        .then((v) => v.first.read<int>('COUNT(*)'));

    final content = NotificationPlanner.dailyReminder(
      l10n,
      dueCount: dueCount,
      newAvailableCount: newAvailable.length,
      weakDueCount: weakCount,
    );

    // Parse time setting (e.g. "19:00")
    final timeParts = _settings.notificationTime.split(':');
    final hour = int.tryParse(timeParts[0]) ?? 19;
    final minute = int.tryParse(timeParts.elementAtOrNull(1) ?? '') ?? 0;
    final first = _nextInstanceOfTime(hour, minute);

    // The counts are only true for the next reminder, so it fires once
    // (suppressed when nothing is due, §15.2). The following days, in case
    // the app isn't opened to reschedule, get copy that can't go stale.
    if (content != null) {
      await _scheduleDaily(l10n, 1001, content, first);
    }
    for (var day = 1; day <= 6; day++) {
      await _scheduleDaily(
        l10n,
        1010 + day,
        NotificationPlanner.dailyReminderGeneric(l10n),
        first.add(Duration(days: day)),
      );
    }
  }

  Future<void> _scheduleDaily(
    AppLocalizations l10n,
    int id,
    NotificationContent content,
    tz.TZDateTime when,
  ) => _plugin.zonedSchedule(
    id,
    content.title,
    content.body,
    when,
    NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminders',
        l10n.dailyReminders,
        channelDescription: l10n.notifDailyRemindersChannelDescription,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: 'qeedu://session/daily',
  );

  Future<void> _scheduleStreakAtRisk(AppLocalizations l10n) async {
    final currentStreakRow = await (_db.select(
      _db.appMeta,
    )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
    final int currentStreak = int.tryParse(currentStreakRow?.value ?? '0') ?? 0;

    final todayKey = dateKey(clock.now());
    final stat = await (_db.select(
      _db.dailyStats,
    )..where((t) => t.dateKey.equals(todayKey))).getSingleOrNull();

    final content = NotificationPlanner.streakAtRisk(
      l10n,
      currentStreak: currentStreak,
      goalMetToday: stat?.goalMet ?? false,
      reviewsDoneToday: stat?.reviewsDone ?? 0,
      dailyGoal: _settings.dailyGoal,
    );

    if (content == null) return;

    final scheduleTime = _nextInstanceOfTime(21, 30);

    await _plugin.zonedSchedule(
      1002,
      content.title,
      content.body,
      scheduleTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_alerts',
          l10n.notifStreakAlertsChannelName,
          channelDescription: l10n.notifStreakAlertsChannelDescription,
        ),
      ),
      // Today only: tomorrow the streak or the goal may have changed.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'qeedu://session/daily',
    );
  }

  Future<void> _scheduleWeeklySummary(AppLocalizations l10n) async {
    // Sun 18:00
    final scheduleTime = _nextInstanceOfSundayTime(18, 0);
    final content = NotificationPlanner.weeklySummary(l10n);

    await _plugin.zonedSchedule(
      1003,
      content.title,
      content.body,
      scheduleTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_summary',
          l10n.weeklySummary,
          channelDescription: l10n.notifWeeklySummaryChannelDescription,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'qeedu://stats',
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.from(clock.now(), tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfSundayTime(int hour, int minute) {
    tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);
    while (scheduledDate.weekday != DateTime.sunday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
