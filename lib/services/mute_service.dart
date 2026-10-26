import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mute_plus/flutter_mute_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_times_model.dart';
import '../utils/constants.dart';
import 'prayer_service.dart';

/// Applies silent/vibrate around Adhan using wall-clock sync.
///
/// Remembers the ringer mode from *before* mute and restores it when the
/// mute window (or test) ends.
class MuteService {
  MuteService({PrayerService? prayerService})
      : _prayerService = prayerService ?? PrayerService();

  final PrayerService _prayerService;

  RingerMode? _previousMode;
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
    final raw = p.getInt(AppConstants.prefMutePreviousMode);
    if (raw != null && raw >= 0 && raw < RingerMode.values.length) {
      _previousMode = RingerMode.values[raw];
    }
  }

  Future<void> _persistMuteState() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(AppConstants.prefMuteActive, _mutedByUs);
    if (_previousMode != null) {
      await p.setInt(AppConstants.prefMutePreviousMode, _previousMode!.index);
    } else {
      await p.remove(AppConstants.prefMutePreviousMode);
    }
  }

  Future<bool> get isPolicyAccessGranted async {
    if (!Platform.isAndroid) return true;
    try {
      return await FlutterMute.isNotificationPolicyAccessGranted;
    } catch (e) {
      debugPrint('MuteService policy check failed: $e');
      return false;
    }
  }

  /// Opens the system Do Not Disturb access list (required by Android).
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
    if (!Platform.isAndroid) {
      debugPrint('MuteService: setMode skipped (not Android)');
      return false;
    }
    try {
      final granted = await isPolicyAccessGranted;
      if (!granted) {
        debugPrint('MuteService: setMode blocked — no DND/policy access');
        return false;
      }
      await FlutterMute.setRingerMode(mode);
      // Some OEMs report a mismatched mode even when the change applied.
      final actual = await getCurrentMode();
      debugPrint('MuteService: set $mode → device=$actual');
      return true;
    } on PlatformException catch (e) {
      debugPrint(
        'MuteService setRingerMode PlatformException: '
        '${e.code} ${e.message}',
      );
      return false;
    } catch (e) {
      debugPrint('MuteService setRingerMode failed: $e');
      return false;
    }
  }

  RingerMode _mapMuteMode(MuteMode mode) =>
      mode == MuteMode.vibrate ? RingerMode.Vibrate : RingerMode.Silent;

  Future<void> reschedule({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    required bool enabled,
    required MuteMode muteMode,
    required int offsetMinutes,
    required int durationMinutes,
  }) async {
    await _hydrateIfNeeded();
    _enabled = enabled;
    _muteMode = muteMode;

    if (!enabled || !Platform.isAndroid) {
      _windows = const [];
      await sync(DateTime.now());
      return;
    }

    final granted = await isPolicyAccessGranted;
    if (!granted) {
      debugPrint('MuteService: notification policy not granted; no windows');
      _windows = const [];
      await sync(DateTime.now());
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
    _windows = windows;
    debugPrint(
      'MuteService: scheduled ${windows.length} window(s); '
      'next=${windows.isEmpty ? "none" : windows.first.start}',
    );
    await sync(now);
  }

  Future<void> sync(DateTime now) async {
    if (!Platform.isAndroid) return;
    await _hydrateIfNeeded();

    final testActive = _testUntil != null && now.isBefore(_testUntil!);
    if (_testUntil != null && !testActive) {
      _testUntil = null;
      _testMode = null;
    }

    final shouldMute = testActive || (_enabled && _isInsideWindow(now));

    if (shouldMute && !_mutedByUs) {
      final mode = testActive ? (_testMode ?? _muteMode) : _muteMode;
      await _enterMute(mode);
    } else if (!shouldMute && _mutedByUs) {
      await _exitMute();
    }
  }

  bool _isInsideWindow(DateTime now) {
    for (final w in _windows) {
      if (!now.isBefore(w.start) && now.isBefore(w.end)) return true;
    }
    return false;
  }

  Future<bool> startTest({
    required MuteMode mode,
    Duration duration = const Duration(seconds: 15),
  }) async {
    if (!Platform.isAndroid) return false;
    await _hydrateIfNeeded();
    final granted = await isPolicyAccessGranted;
    if (!granted) {
      debugPrint('MuteService: test blocked — no policy access');
      return false;
    }
    _testMode = mode;
    _testUntil = DateTime.now().add(duration);
    await sync(DateTime.now());
    return _mutedByUs;
  }

  Future<void> _enterMute(MuteMode muteMode) async {
    if (_mutedByUs) return;

    // Remember whatever the phone was on *before* we change it.
    final current = await getCurrentMode();
    _previousMode = current ?? RingerMode.Normal;
    debugPrint('MuteService: entering $muteMode (was $_previousMode)');

    final ok = await setMode(_mapMuteMode(muteMode));
    if (!ok) {
      debugPrint('MuteService: enter failed');
      _previousMode = null;
      _mutedByUs = false;
      await _persistMuteState();
      return;
    }
    _mutedByUs = true;
    await _persistMuteState();
  }

  /// Restores the ringer mode that was active before mute started.
  Future<void> _exitMute() async {
    if (!_mutedByUs && _previousMode == null) return;

    final restore = _previousMode ?? RingerMode.Normal;
    debugPrint('MuteService: period ended → restore $restore');
    await setMode(restore);
    _mutedByUs = false;
    _previousMode = null;
    await _persistMuteState();
  }

  void dispose() {
    _windows = const [];
    _testUntil = null;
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
