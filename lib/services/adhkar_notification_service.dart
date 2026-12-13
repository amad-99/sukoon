import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';

/// Schedules daily / repeating local reminders for adhkar.
class AdhkarNotificationService {
  AdhkarNotificationService();

  static const _channelId = 'adhkar_reminders';
  static const _channelName = 'Adhkar reminders';

  /// Fixed reminders: morning / evening / after prayer.
  static const _fixedIdBase = 4200;

  /// Expanded custom times (repeating intervals use many IDs).
  static const _customIdBase = 4300;
  static const _maxCustomNotificationIds = 120;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('AdhkarNotificationService timezone fallback: $e');
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelId,
              _channelName,
              description:
                  'Reminders to recite morning, evening, and post-prayer adhkar',
              importance: Importance.defaultImportance,
            ),
          );
    }

    _ready = true;
  }

  Future<bool> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    }
    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  Future<void> syncFromSettings(
    AppSettings settings, {
    required String languageCode,
  }) async {
    await init();
    await _cancelAll();

    if (!settings.adhkarRemindersEnabled) return;

    final config = settings.adhkarReminderConfig;
    var nextId = _customIdBase;

    Future<void> scheduleOne({
      required int id,
      required int hour,
      required int minute,
      required String title,
      required String body,
    }) async {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        _nextInstance(hour, minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription:
                'Reminders to recite morning, evening, and post-prayer adhkar',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    if (config.morning.enabled) {
      final msg = _fixedCopy(languageCode, 'morning');
      await scheduleOne(
        id: _fixedIdBase,
        hour: config.morning.hour,
        minute: config.morning.minute,
        title: msg.title,
        body: msg.body,
      );
    }
    if (config.evening.enabled) {
      final msg = _fixedCopy(languageCode, 'evening');
      await scheduleOne(
        id: _fixedIdBase + 1,
        hour: config.evening.hour,
        minute: config.evening.minute,
        title: msg.title,
        body: msg.body,
      );
    }
    if (config.afterPrayer.enabled) {
      final msg = _fixedCopy(languageCode, 'afterPrayer');
      await scheduleOne(
        id: _fixedIdBase + 2,
        hour: config.afterPrayer.hour,
        minute: config.afterPrayer.minute,
        title: msg.title,
        body: msg.body,
      );
    }

    for (final custom in config.custom) {
      if (!custom.enabled) continue;
      final msg = _customCopy(languageCode, custom.note);
      final times = custom.expandDailyTimes();
      for (final t in times) {
        if (nextId >= _customIdBase + _maxCustomNotificationIds) break;
        await scheduleOne(
          id: nextId++,
          hour: t.hour,
          minute: t.minute,
          title: msg.title,
          body: msg.body,
        );
      }
    }
  }

  Future<void> _cancelAll() async {
    for (var i = 0; i < 3; i++) {
      await _plugin.cancel(_fixedIdBase + i);
    }
    for (var i = 0; i < _maxCustomNotificationIds; i++) {
      await _plugin.cancel(_customIdBase + i);
    }
  }

  tz.TZDateTime _nextInstance(int hour, int minute) {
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

  ({String title, String body}) _customCopy(String lang, String note) {
    final trimmed = note.trim();
    final title = switch (lang) {
      'ar' => 'تذكير مخصص',
      'ku' => 'بیرخستنەوەی تایبەت',
      _ => 'Custom reminder',
    };
    if (trimmed.isNotEmpty) return (title: title, body: trimmed);
    return switch (lang) {
      'ar' => (title: title, body: 'حان وقت ذكرك.'),
      'ku' => (title: title, body: 'کاتی زیکرەکەتە.'),
      _ => (title: title, body: 'Time for your remembrance.'),
    };
  }

  ({String title, String body}) _fixedCopy(String lang, String kind) {
    switch (kind) {
      case 'morning':
        return switch (lang) {
          'ar' => (
              title: 'أذكار الصباح',
              body: 'حان وقت أذكار الصباح — اذكر الله واطمئن قلبك.',
            ),
          'ku' => (
              title: 'زیکرەکانی بەیان',
              body: 'کاتی زیکرەکانی بەیانە — یادی خوا بکە و دڵت ئارام بکە.',
            ),
          _ => (
              title: 'Morning Adhkar',
              body:
                  'Time for your morning adhkar — remember Allah and find calm.',
            ),
        };
      case 'evening':
        return switch (lang) {
          'ar' => (
              title: 'أذكار المساء',
              body: 'حان وقت أذكار المساء — لا تنسَ وردك اليومي.',
            ),
          'ku' => (
              title: 'زیکرەکانی ئێوارە',
              body: 'کاتی زیکرەکانی ئێوارەیە — وردی ڕۆژانەت لەبیر مەکە.',
            ),
          _ => (
              title: 'Evening Adhkar',
              body: 'Time for your evening adhkar — keep your daily wird.',
            ),
        };
      default:
        return switch (lang) {
          'ar' => (
              title: 'أذكار بعد الصلاة',
              body: 'بعد صلاتك — اقرأ أذكار ما بعد الصلاة.',
            ),
          'ku' => (
              title: 'زیکرەکانی دوای نوێژ',
              body: 'دوای نوێژەکەت — زیکرەکانی دوای نوێژ بخوێنەوە.',
            ),
          _ => (
              title: 'After-prayer Adhkar',
              body: 'After your prayer — recite the post-salah adhkar.',
            ),
        };
    }
  }
}
