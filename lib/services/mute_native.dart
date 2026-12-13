import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Native Android channel for background mute alarms + OEM-resistant mute.
class MuteNative {
  MuteNative._();

  static const _channel = MethodChannel('sukoon/mute_native');

  static bool get _android => Platform.isAndroid;

  static Future<bool> isPolicyAccessGranted() async {
    if (!_android) return true;
    try {
      final v = await _channel.invokeMethod<bool>('isNotificationPolicyAccessGranted');
      return v ?? false;
    } catch (e) {
      debugPrint('MuteNative.isPolicyAccessGranted: $e');
      return false;
    }
  }

  static Future<void> openNotificationPolicySettings() async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('openNotificationPolicySettings');
    } catch (e) {
      debugPrint('MuteNative.openNotificationPolicySettings: $e');
    }
  }

  static Future<bool> canScheduleExactAlarms() async {
    if (!_android) return true;
    try {
      final v = await _channel.invokeMethod<bool>('canScheduleExactAlarms');
      return v ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> openExactAlarmSettings() async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('openExactAlarmSettings');
    } catch (e) {
      debugPrint('MuteNative.openExactAlarmSettings: $e');
    }
  }

  static Future<bool> isIgnoringBatteryOptimizations() async {
    if (!_android) return true;
    try {
      final v =
          await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return v ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> requestIgnoreBatteryOptimizations() async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('requestIgnoreBatteryOptimizations');
    } catch (e) {
      debugPrint('MuteNative.requestIgnoreBatteryOptimizations: $e');
    }
  }

  static Future<void> openBatteryOptimizationSettings() async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('openBatteryOptimizationSettings');
    } catch (e) {
      debugPrint('MuteNative.openBatteryOptimizationSettings: $e');
    }
  }

  /// [config] lets Android keep planning windows from its stored prayer
  /// schedule after [windows] run out (app not opened for days).
  static Future<void> scheduleWindows(
    List<Map<String, dynamic>> windows, {
    required Map<String, Object> config,
  }) async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('scheduleMuteWindows', {
        'windows': windows,
        'config': config,
      });
    } catch (e) {
      debugPrint('MuteNative.scheduleWindows: $e');
    }
  }

  static Future<void> cancelWindows() async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('cancelMuteWindows');
    } catch (e) {
      debugPrint('MuteNative.cancelWindows: $e');
    }
  }

  static Future<bool> applyMuteNow(String mode, {int? endMs}) async {
    if (!_android) return false;
    try {
      final v = await _channel.invokeMethod<bool>('applyMuteNow', {
        'mode': mode,
        if (endMs != null) 'endMs': endMs,
      });
      return v ?? false;
    } catch (e) {
      debugPrint('MuteNative.applyMuteNow: $e');
      return false;
    }
  }

  static Future<void> restoreMuteNow() async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>('restoreMuteNow');
    } catch (e) {
      debugPrint('MuteNative.restoreMuteNow: $e');
    }
  }
}
