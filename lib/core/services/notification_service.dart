import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_ext.dart';
import '../app_locale.dart';
import '../notification_prefs_keys.dart';

/// Локальні push-нагадування (singleton).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _idWater = 91001;
  static const int _idWorkout = 91002;
  static const int _idWeight = 91003;

  static const String _channelWater = 'water_channel';
  static const String _channelWorkout = 'workout_channel';
  static const String _channelWeight = 'weight_channel';
  static const String _channelTest = 'test_channel';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<AppLocalizations> _l10n([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final code = p.getString(kAppLocalePrefsKey);
    return l10nFor(Locale(code == 'en' ? 'en' : 'uk'));
  }

  Future<void> init() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Kyiv'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _plugin.initialize(initSettings);
      await _ensureAndroidChannels();

      _initialized = true;
    } catch (e, st) {
      dev.log('NotificationService.init failed', error: e, stackTrace: st);
    }
  }

  Future<void> _ensureAndroidChannels([SharedPreferences? prefs]) async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return;

      final l10n = await _l10n(prefs);

      final channels = [
        AndroidNotificationChannel(
          _channelWater,
          l10n.notificationChannelWater,
          description: l10n.notificationChannelWaterDesc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          _channelWorkout,
          l10n.notificationChannelWorkout,
          description: l10n.notificationChannelWorkoutDesc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          _channelWeight,
          l10n.notificationChannelWeight,
          description: l10n.notificationChannelWeightDesc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          _channelTest,
          l10n.notificationTestTitle,
          description: l10n.notificationTestBody,
          importance: Importance.max,
        ),
      ];

      for (final ch in channels) {
        await android.createNotificationChannel(ch);
      }
    } catch (e, st) {
      dev.log('_ensureAndroidChannels failed', error: e, stackTrace: st);
    }
  }

  /// Запит дозволів на сповіщення (після онбордингу, не при старті).
  Future<void> requestPermission() async {
    if (!_initialized) await init();
    if (!_initialized) return;
    try {
      if (Platform.isAndroid) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        await androidPlugin?.requestNotificationsPermission();

        final exactAlarmGranted =
            await androidPlugin?.requestExactAlarmsPermission();
        debugPrint('Exact alarm permission granted: $exactAlarmGranted');
      }

      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e, st) {
      dev.log('requestPermission failed', error: e, stackTrace: st);
    }
  }

  Future<void> _ensureReadyForScheduling() async {
    if (!_initialized) await init();
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e, st) {
      dev.log('cancelAll failed', error: e, stackTrace: st);
    }
  }

  Future<void> scheduleDebugTestNotificationIn5Seconds([
    SharedPreferences? prefs,
  ]) async {
    await _ensureReadyForScheduling();
    final l10n = await _l10n(prefs);
    final when =
        tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
    debugPrint('Scheduling debug test notification for: $when');
    debugPrint('Current time: ${tz.TZDateTime.now(tz.local)}');
    await _plugin.zonedSchedule(
      99,
      l10n.notificationTestTitle,
      l10n.notificationTestBody,
      when,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelTest,
          l10n.notificationTestTitle,
          channelDescription: l10n.notificationTestBody,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleWaterReminder({
    required int hour,
    required int minute,
    SharedPreferences? prefs,
  }) async {
    try {
      await _ensureReadyForScheduling();
      if (!_initialized) return;
      final l10n = await _l10n(prefs);
      await _plugin.cancel(_idWater);
      final when = _nextDailyInstance(hour, minute);
      debugPrint('Scheduling water notification for: $when');
      debugPrint('Current time: ${tz.TZDateTime.now(tz.local)}');
      await _plugin.zonedSchedule(
        _idWater,
        l10n.notificationWaterTitle,
        l10n.notificationWaterBody,
        when,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelWater,
            l10n.notificationChannelWater,
            channelDescription: l10n.notificationChannelWaterDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e, st) {
      dev.log('scheduleWaterReminder failed', error: e, stackTrace: st);
    }
  }

  Future<void> scheduleWorkoutReminder({
    required int hour,
    required int minute,
    SharedPreferences? prefs,
  }) async {
    try {
      await _ensureReadyForScheduling();
      if (!_initialized) return;
      final l10n = await _l10n(prefs);
      await _plugin.cancel(_idWorkout);
      final when = _nextDailyInstance(hour, minute);
      debugPrint('Scheduling workout notification for: $when');
      debugPrint('Current time: ${tz.TZDateTime.now(tz.local)}');
      await _plugin.zonedSchedule(
        _idWorkout,
        l10n.notificationWorkoutTitle,
        l10n.notificationWorkoutBody,
        when,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelWorkout,
            l10n.notificationChannelWorkout,
            channelDescription: l10n.notificationChannelWorkoutDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e, st) {
      dev.log('scheduleWorkoutReminder failed', error: e, stackTrace: st);
    }
  }

  Future<void> scheduleWeightReminder([SharedPreferences? prefs]) async {
    try {
      await _ensureReadyForScheduling();
      if (!_initialized) return;
      final l10n = await _l10n(prefs);
      await _plugin.cancel(_idWeight);
      final when = _nextInstanceOfWeekday(DateTime.monday, 9, 0);
      debugPrint('Scheduling weight notification for: $when');
      debugPrint('Current time: ${tz.TZDateTime.now(tz.local)}');
      await _plugin.zonedSchedule(
        _idWeight,
        l10n.notificationWeightTitle,
        l10n.notificationWeightBody,
        when,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelWeight,
            l10n.notificationChannelWeight,
            channelDescription: l10n.notificationChannelWeightDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e, st) {
      dev.log('scheduleWeightReminder failed', error: e, stackTrace: st);
    }
  }

  Future<void> applySavedSchedules(SharedPreferences prefs) async {
    try {
      if (!_initialized) await init();
      if (!_initialized) return;

      await _ensureAndroidChannels(prefs);

      await _plugin.cancel(_idWater);
      await _plugin.cancel(_idWorkout);
      await _plugin.cancel(_idWeight);

      final waterOn =
          prefs.getBool(NotificationPrefsKeys.waterEnabled) ?? true;
      if (waterOn) {
        final wh = prefs.getInt(NotificationPrefsKeys.waterHour) ?? 10;
        final wm = prefs.getInt(NotificationPrefsKeys.waterMinute) ?? 0;
        await scheduleWaterReminder(hour: wh, minute: wm, prefs: prefs);
      }

      final workoutOn =
          prefs.getBool(NotificationPrefsKeys.workoutEnabled) ?? true;
      if (workoutOn) {
        final kh = prefs.getInt(NotificationPrefsKeys.workoutHour) ?? 18;
        final km = prefs.getInt(NotificationPrefsKeys.workoutMinute) ?? 0;
        await scheduleWorkoutReminder(hour: kh, minute: km, prefs: prefs);
      }

      final weightOn =
          prefs.getBool(NotificationPrefsKeys.weightEnabled) ?? true;
      if (weightOn) {
        await scheduleWeightReminder(prefs);
      }
    } catch (e, st) {
      dev.log('applySavedSchedules failed', error: e, stackTrace: st);
    }
  }

  tz.TZDateTime _nextDailyInstance(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekday(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    for (var i = 0; i < 370; i++) {
      if (scheduled.weekday == weekday && scheduled.isAfter(now)) {
        return scheduled;
      }
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
