import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/location_data.dart';
import '../models/prayer_times_model.dart';
import '../views/widgets/prayer_name_l10n.dart';

/// Pushes next-prayer data to the Android home-screen widget.
class WidgetNative {
  WidgetNative._();

  static const _channel = MethodChannel('sukoon/widget_native');

  static bool get _android => Platform.isAndroid;

  /// Persist today's schedule (+ tomorrow Fajr) so the widget can advance offline.
  static Future<void> syncPrayerWidget({
    required String languageCode,
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    LocationData? location,
  }) async {
    if (!_android) return;
    try {
      final l10n = lookupAppLocalizations(Locale(languageCode));
      final entries = <Map<String, Object>>[
        for (final e in today.asList)
          {
            'name': e.key.label(l10n),
            'ms': e.value.millisecondsSinceEpoch,
          },
        {
          'name': PrayerName.fajr.label(l10n),
          'ms': tomorrow.fajr.millisecondsSinceEpoch,
        },
      ];
      await _channel.invokeMethod<void>('updatePrayerWidget', {
        'nextLabel': l10n.nextPrayer,
        'remainingLabel': l10n.countdown,
        'city': location?.displayName ?? '',
        'rtl': languageCode == 'ar' || languageCode == 'ku',
        'schedule': entries,
      });
    } catch (e) {
      debugPrint('WidgetNative.syncPrayerWidget: $e');
    }
  }
}
