import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_times_model.dart';
import '../utils/constants.dart';
import 'mute_native.dart';

/// Schedules silent/vibrate around Adhan via native AlarmManager (works in
/// background) and keeps a foreground sync as backup while the UI is alive.
class MuteService {
  MuteService();

  bool _mutedByUs = false;
  bool _enabled = false;
  MuteMode _muteMode = MuteMode.silent;
  List<_MuteWindow> _windows = const [];
  DateTime? _testUntil;
  MuteMode? _testMode;
  bool _hydrated = false;

  bool get isMutedByUs => _mutedByUs;
  bool get isEnabled => _enabled;
  DateTime? get nextWindowStart {
    final now = DateTime.now();
    for (final w in _windows) {
      if (w.start.isAfter(now)) return w.start;
    }
    return null;
  }

  Future<void> _hydrateIfNeeded() async {
    if (_hydrated) return;
    _hydrated = true;
    final p = await SharedPreferences.getInstance();
    _mutedByUs = p.getBool(AppConstants.prefMuteActive) ?? false;
  }

  Future<void> _persistMuted(bool value) async {
    _mutedByUs = value;
    final p = await SharedPreferences.getInstance();
    await p.setBool(AppConstants.prefMuteActive, value);
  }

  Future<bool> get isPolicyAccessGranted async {
    if (!Platform.isAndroid) return true;
    return MuteNative.isPolicyAccessGranted();
  }

  Future<void> openNotificationPolicySettings() =>
      MuteNative.openNotificationPolicySettings();

  Future<bool> get canScheduleExactAlarms async =>
      MuteNative.canScheduleExactAlarms();

  Future<void> openExactAlarmSettings() => MuteNative.openExactAlarmSettings();

  Future<bool> get isIgnoringBatteryOptimizations async =>
      MuteNative.isIgnoringBatteryOptimizations();

  Future<void> requestIgnoreBatteryOptimizations() =>
      MuteNative.requestIgnoreBatteryOptimizations();

  Future<void> openBatteryOptimizationSettings() =>
      MuteNative.openBatteryOptimizationSettings();

  String _modeKey(MuteMode mode) =>
      mode == MuteMode.vibrate ? 'vibrate' : 'silent';

  Future<void> reschedule({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    required bool enabled,
    required MuteMode muteMode,
    required int offsetMinutes,
    required int durationMinutes,
    int? fridayDurationMinutes,
  }) async {
    await _hydrateIfNeeded();
    _enabled = enabled;
    _muteMode = muteMode;

    if (!enabled || !Platform.isAndroid) {
      _windows = const [];
      await MuteNative.cancelWindows();
      await _clearPersistedSchedule();
      await sync(DateTime.now());
      return;
    }

    final now = DateTime.now();
    final windows = <_MuteWindow>[];
    final fridayDuration = (fridayDurationMinutes ?? durationMinutes).clamp(5, 300);

    for (final day in [today, tomorrow]) {
      for (final entry in day.asList) {
        if (entry.key == PrayerName.sunrise) continue;
        final isFridayDhuhr = day.date.weekday == DateTime.friday &&
            entry.key == PrayerName.dhuhr;
        final length = isFridayDhuhr ? fridayDuration : durationMinutes;
        final start = entry.value.add(Duration(minutes: offsetMinutes));
        final end = start.add(Duration(minutes: length));
        if (end.isAfter(now)) {
          windows.add(_MuteWindow(start: start, end: end));
        }
      }
    }

    windows.sort((a, b) => a.start.compareTo(b.start));
    _windows = windows;

    final payload = windows
        .map(
          (w) => <String, dynamic>{
            'startMs': w.start.millisecondsSinceEpoch,
            'endMs': w.end.millisecondsSinceEpoch,
            'mode': _modeKey(muteMode),
          },
        )
        .toList();

    await _persistScheduleJson(payload);
    await MuteNative.scheduleWindows(
      payload,
      config: {
        'enabled': true,
        'mode': _modeKey(muteMode),
        'offsetMinutes': offsetMinutes,
        'durationMinutes': durationMinutes,
        'fridayDurationMinutes': fridayDuration,
      },
    );

    debugPrint(
      'MuteService: scheduled ${windows.length} native window(s); '
      'next=${windows.isEmpty ? "none" : windows.first.start}',
    );
    await sync(now);
  }

  Future<void> _persistScheduleJson(List<Map<String, dynamic>> windows) async {
    final p = await SharedPreferences.getInstance();
    // Also write to the native prefs file name via channel schedule (MuteScheduler
    // receives windows). Persist for Dart + boot receiver via native prefs:
    // Boot receiver reads from MuteAlarmReceiver.PREFS — write via scheduleWindows
    // side-effect. Duplicate JSON into Flutter prefs for debugging.
    await p.setString(AppConstants.prefMuteScheduleJson, jsonEncode(windows));
  }

  Future<void> _clearPersistedSchedule() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(AppConstants.prefMuteScheduleJson);
  }

  Future<void> sync(DateTime now) async {
    if (!Platform.isAndroid) return;
    await _hydrateIfNeeded();

    final testActive = _testUntil != null && now.isBefore(_testUntil!);
    if (_testUntil != null && !testActive) {
      _testUntil = null;
      _testMode = null;
      await MuteNative.restoreMuteNow();
      await _persistMuted(false);
      return;
    }

    final shouldMute = testActive || (_enabled && _isInsideWindow(now));

    if (shouldMute && !_mutedByUs) {
      final mode = testActive ? (_testMode ?? _muteMode) : _muteMode;
      final endMs = testActive
          ? _testUntil!.millisecondsSinceEpoch
          : _activeWindowEnd(now)?.millisecondsSinceEpoch;
      final ok = await MuteNative.applyMuteNow(
        _modeKey(mode),
        endMs: endMs,
      );
      await _persistMuted(ok);
    } else if (!shouldMute && _mutedByUs && !testActive) {
      // Exit is normally handled by native EXIT alarm; this is a safety net
      // when the UI is open and the window has ended.
      await MuteNative.restoreMuteNow();
      await _persistMuted(false);
    }
  }

  bool _isInsideWindow(DateTime now) {
    for (final w in _windows) {
      if (!now.isBefore(w.start) && now.isBefore(w.end)) return true;
    }
    return false;
  }

  DateTime? _activeWindowEnd(DateTime now) {
    for (final w in _windows) {
      if (!now.isBefore(w.start) && now.isBefore(w.end)) return w.end;
    }
    return null;
  }

  Future<bool> startTest({
    required MuteMode mode,
    Duration duration = const Duration(seconds: 15),
  }) async {
    if (!Platform.isAndroid) return false;
    await _hydrateIfNeeded();
    final until = DateTime.now().add(duration);
    final ok = await MuteNative.applyMuteNow(
      _modeKey(mode),
      endMs: until.millisecondsSinceEpoch,
    );
    if (!ok) {
      debugPrint('MuteService: test apply failed');
      return false;
    }
    await _persistMuted(true);
    _testMode = mode;
    _testUntil = until;
    // Restore after [duration] even if UI is backgrounded.
    unawaited(
      Future<void>.delayed(duration, () async {
        if (_testUntil == null) return;
        _testUntil = null;
        _testMode = null;
        await MuteNative.restoreMuteNow();
        await _persistMuted(false);
      }),
    );
    return true;
  }

  void dispose() {
    _windows = const [];
    _testUntil = null;
  }
}

class _MuteWindow {
  _MuteWindow({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}
