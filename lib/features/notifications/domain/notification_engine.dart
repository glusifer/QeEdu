import 'dart:io';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart' show visibleForTesting;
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

  static bool _timezonesLoaded = false;

  /// Loads the time-zone database, once, and the device zone, which can change
  /// while the app runs: on a journey, for one. Scheduling awaits it, so a
  /// schedule made right after launch can't run before the zone is known
  /// (audit F-18).
  static Future<void> initializeTimezones() async {
    if (!_timezonesLoaded) {
      tz.initializeTimeZones();
      _timezonesLoaded = true;
    }
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      // Without the zone's name its present offset still puts reminders at
      // the right time, until the clocks change. UTC would be hours off.
      tz.setLocalLocation(
        tz.Location('device', const [tz.minTime], const [0], [
          tz.TimeZone(
            DateTime.now().timeZoneOffset.inMilliseconds,
            isDst: false,
            abbreviation: DateTime.now().timeZoneName,
          ),
        ]),
      );
    }
  }

  Future<void> init(Future<void> Function(String payload) onDeepLink) async {
    const androidInit = AndroidInitializationSettings('ic_stat_qeedu');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        if (details.payload != null) {
          await onDeepLink(details.payload!);
        }
      },
    );

    // The callback above only hears taps while the app runs. A tap that
    // started the app has to be asked for, once: the answer stays the same
    // when the app restarts itself after a restore (audit C-19).
    if (_launchHandled) return;
    _launchHandled = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if (launch != null && launch.didNotificationLaunchApp && payload != null) {
      await onDeepLink(payload);
    }
  }

  static bool _launchHandled = false;

  @visibleForTesting
  static void resetLaunchHandled() => _launchHandled = false;

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final result = await _android?.requestNotificationsPermission();
      return result ?? false;
    }
    return false;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Whether Android lets the app send reminders at the exact minute. Without
  /// this access, which only the learner can give in the system settings, it
  /// may deliver them up to an hour late.
  Future<bool> canBeOnTime() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  /// Opens the system page for that access and returns the answer.
  Future<bool> askToBeOnTime() async =>
      await _android?.requestExactAlarmsPermission() ?? false;

  /// How [_schedule] sends everything. The learner can take the access back
  /// at any time, so it is asked for on every run.
  AndroidScheduleMode _mode = AndroidScheduleMode.inexactAllowWhileIdle;

  Future<void> _lastSchedule = Future.value();

  /// Replaces every scheduled notification by what the settings and the
  /// study data ask for now. Calls run one after the other: overlapping ones
  /// could bring back a reminder that was just switched off (audit G-15).
  Future<void> scheduleAllEnabled() =>
      _lastSchedule = _lastSchedule.catchError((_) {}).then((_) => _schedule());

  Future<void> _schedule() async {
    await initializeTimezones();
    await _plugin.cancelAll();

    if (!_settings.notificationsEnabled) return;

    _mode = await canBeOnTime()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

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
    // Nothing comes up on the later days either.
    if (await _db.packsDao.allPaused()) return;

    // Parse time setting (e.g. "19:00")
    final timeParts = _settings.notificationTime.split(':');
    final hour = int.tryParse(timeParts[0]) ?? 19;
    final minute = int.tryParse(timeParts.elementAtOrNull(1) ?? '') ?? 0;
    final first = _nextInstanceOfTime(hour, minute);

    // What will be waiting on the study day the reminder fires in, not what
    // is waiting now: after today's session that is often nothing (O-09).
    final endOfDayMs = logicalDayEnd(first).millisecondsSinceEpoch;
    final content = NotificationPlanner.dailyReminder(
      l10n,
      dueCount: await _learningDao.getDueCount(endOfDayMs),
      newAvailableCount: await _learningDao.getNewLeftToday(
        _settings.dailyNewLimit,
        logicalDayStart(first).millisecondsSinceEpoch,
      ),
      weakDueCount: await _learningDao.getWeakCount(dueByMs: endOfDayMs),
    );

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
        _daysAfter(first, day),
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
    androidScheduleMode: _mode,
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
    final goalMet = stat?.goalMet ?? false;

    // With today's goal met, the next evening at risk is tomorrow's, which
    // matters most if the app isn't opened tomorrow (audit C-18). With it
    // open, only tonight's alert makes sense: after that the streak is gone.
    var when = _nextInstanceOfTime(21, 30);
    if (goalMet && dateKey(when) == todayKey) when = _daysAfter(when, 1);
    if (!goalMet && dateKey(when) != todayKey) return;

    final content = NotificationPlanner.streakAtRisk(
      l10n,
      currentStreak: currentStreak,
      reviewsDoneToday: goalMet ? 0 : stat?.reviewsDone ?? 0,
      dailyGoal: _settings.dailyGoal,
    );
    if (content == null) return;

    await _plugin.zonedSchedule(
      1002,
      content.title,
      content.body,
      when,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_alerts',
          l10n.notifStreakAlertsChannelName,
          channelDescription: l10n.notifStreakAlertsChannelDescription,
        ),
      ),
      // Once: by the next evening the streak or the goal may have changed.
      androidScheduleMode: _mode,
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
      androidScheduleMode: _mode,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'qeedu://stats',
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.from(clock.now(), tz.local);
    final scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    return scheduledDate.isBefore(now)
        ? _daysAfter(scheduledDate, 1)
        : scheduledDate;
  }

  /// The same time of day [days] later, also across a clock change.
  tz.TZDateTime _daysAfter(tz.TZDateTime date, int days) => tz.TZDateTime(
    tz.local,
    date.year,
    date.month,
    date.day + days,
    date.hour,
    date.minute,
  );

  tz.TZDateTime _nextInstanceOfSundayTime(int hour, int minute) {
    final next = _nextInstanceOfTime(hour, minute);
    return _daysAfter(next, DateTime.sunday - next.weekday);
  }
}
