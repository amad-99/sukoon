import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_mute_plus/flutter_mute_plus.dart';

import '../models/prayer_times_model.dart';
import 'prayer_service.dart';

/// Wraps Android AudioManager via flutter_mute_plus and schedules mute windows.
class MuteService {
  MuteService({PrayerService? prayerService})
      : _prayerService = prayerService ?? PrayerService();

  final PrayerService _prayerService;
  final List<Timer> _timers = [];
  RingerMode? _previousMode;
  bool _mutedByUs = false;

  Future<bool> get isPolicyAccessGranted async {
    if (!Platform.isAndroid) return true;
    try {
      return await FlutterMute.isNotificationPolicyAccessGranted;
    } catch (e) {
      debugPrint('MuteService policy check failed: $e');
      return false;
    }
  }

  /// Opens system screen for Notification Policy Access (Android 7+).
  Future<void> openNotificationPolicySettings() async {
    if (!Platform.isAndroid) return;
    try {
      await FlutterMute.openNotificationPolicySettings();
    } catch (e) {
      debugPrint('MuteService open settings failed: $e');
    }
  }

  Future<RingerMode?> getCurrentMode() async {
    if (!Platform.isAndroid) return null;
    try {
      return await FlutterMute.getRingerMode();
    } catch (e) {
      debugPrint('MuteService getRingerMode failed: $e');
      return null;
    }
  }

  Future<bool> setMode(RingerMode mode) async {
    if (!Platform.isAndroid) return false;
    try {
      final granted = await isPolicyAccessGranted;
      if (!granted) return false;
      await FlutterMute.setRingerMode(mode);
      return true;
    } catch (e) {
      debugPrint('MuteService setRingerMode failed: $e');
      return false;
    }
  }

  RingerMode _mapMuteMode(MuteMode mode) =>
      mode == MuteMode.vibrate ? RingerMode.Vibrate : RingerMode.Silent;

  /// Cancels pending mute/unmute timers.
  void cancelScheduled() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  /// Schedules silent/vibrate windows around today's (and tomorrow's) Adhans.
  ///
  /// [offsetMinutes]: negative = before Adhan, positive = after.
  /// [durationMinutes]: how long to hold the mute mode.
  Future<void> reschedule({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    required bool enabled,
    required MuteMode muteMode,
    required int offsetMinutes,
    required int durationMinutes,
  }) async {
    cancelScheduled();
    if (!enabled || !Platform.isAndroid) return;

    final granted = await isPolicyAccessGranted;
    if (!granted) {
      debugPrint('MuteService: notification policy not granted; skip schedule');
      return;
    }

    final now = DateTime.now();
    final windows = <_MuteWindow>[];

    for (final day in [today, tomorrow]) {
      for (final adhan in _prayerService.adhanTimes(day)) {
        final start = adhan.add(Duration(minutes: offsetMinutes));
        final end = start.add(Duration(minutes: durationMinutes));
        if (end.isAfter(now)) {
          windows.add(_MuteWindow(start: start, end: end));
        }
      }
    }

    windows.sort((a, b) => a.start.compareTo(b.start));

    for (final window in windows) {
      final startDelay = window.start.difference(now);
      final endDelay = window.end.difference(now);

      if (startDelay.isNegative && !endDelay.isNegative) {
        // Already inside a mute window — apply immediately.
        unawaited(_enterMute(muteMode));
        _timers.add(Timer(endDelay, _exitMute));
      } else if (!startDelay.isNegative) {
        _timers.add(Timer(startDelay, () => unawaited(_enterMute(muteMode))));
        _timers.add(Timer(endDelay, _exitMute));
      }
    }
  }

  Future<void> _enterMute(MuteMode muteMode) async {
    if (_mutedByUs) return;
    _previousMode = await getCurrentMode();
    final ok = await setMode(_mapMuteMode(muteMode));
    _mutedByUs = ok;
  }

  Future<void> _exitMute() async {
    if (!_mutedByUs) return;
    final restore = _previousMode ?? RingerMode.Normal;
    await setMode(restore);
    _mutedByUs = false;
    _previousMode = null;
  }

  void dispose() {
    cancelScheduled();
    if (_mutedByUs) {
      unawaited(_exitMute());
    }
  }
}

class _MuteWindow {
  _MuteWindow({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}
