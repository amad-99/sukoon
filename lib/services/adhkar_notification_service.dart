import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/adhkar_reminder.dart';
import '../models/app_settings.dart';

/// Schedules daily local reminders so the user remembers their adhkar.
class AdhkarNotificationService {
  AdhkarNotificationService();

  static const _channelId = 'adhkar_reminders';
  static const _channelName = 'Adhkar reminders';
  static const _idBase = 4200;
  static const _maxSlots = 12;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;

    tz_data.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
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

    final slots = settings.effectiveAdhkarReminders.take(_maxSlots).toList();
    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      final message = _messageFor(languageCode, slot);
      await _plugin.zonedSchedule(
        _idBase + i,
        message.title,
        message.body,
        _nextInstance(slot.hour, slot.minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription:
                'Reminders to recite morning, evening, and post-prayer adhkar',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(message.body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> _cancelAll() async {
    for (var i = 0; i < _maxSlots; i++) {
      await _plugin.cancel(_idBase + i);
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

  ({String title, String body}) _messageFor(
    String lang,
    AdhkarReminderSlot slot,
  ) {
    final note = slot.customNote.trim();
    final base = _copy(lang, slot.focus);
    if (note.isEmpty) return base;
    if (slot.focus == AdhkarReminderFocus.custom) {
      return (title: base.title, body: note);
    }
    return (title: base.title, body: '$note\n${base.body}');
  }

  ({String title, String body}) _copy(String lang, AdhkarReminderFocus focus) {
    switch (focus) {
      case AdhkarReminderFocus.morning:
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
      case AdhkarReminderFocus.evening:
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
      case AdhkarReminderFocus.afterPrayer:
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
      case AdhkarReminderFocus.custom:
        return switch (lang) {
          'ar' => (title: 'تذكير الأذكار', body: 'حان وقت ذكرك.'),
          'ku' => (title: 'بیرخستنەوەی زیکر', body: 'کاتی زیکرەکەتە.'),
          _ => (title: 'Adhkar reminder', body: 'Time for your remembrance.'),
        };
    }
  }
}
