import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/location_data.dart';
import '../models/prayer_times_model.dart';
import '../views/widgets/prayer_name_l10n.dart';

/// Pushes prayer schedule data to the Android home-screen widgets.
class WidgetNative {
  WidgetNative._();

  static const _channel = MethodChannel('sukoon/widget_native');

  /// Seed horizon from Flutter; Android refills forever from saved lat/lng.
  static const scheduleHorizonDays = 30;

  static bool get _android => Platform.isAndroid;

  /// Persist [days] of prayer times + location so native code can self-extend.
  static Future<void> syncPrayerWidget({
    required String languageCode,
    required List<DailyPrayerTimes> days,
    LocationData? location,
  }) async {
    if (!_android) return;
    if (days.isEmpty) return;
    try {
      final l10n = lookupAppLocalizations(Locale(languageCode));
      final entries = <Map<String, Object>>[
        for (final day in days)
          for (final e in day.asList)
            {
              'key': e.key.name,
              'name': e.key.label(l10n),
              'ms': e.value.millisecondsSinceEpoch,
            },
      ];
      final city = localizedPlaceLabel(
        l10n,
        cityId: location?.cityId,
        cityName: location?.cityName,
        countryCode: location?.countryCode,
        countryName: location?.countryName,
      );
      await _channel.invokeMethod<void>('updatePrayerWidget', {
        'nextLabel': l10n.nextPrayer,
        'remainingLabel': l10n.countdown,
        'dailyTitle': l10n.widgetDailyTitle,
        'city': city,
        'rtl': languageCode == 'ar' || languageCode == 'ku',
        'schedule': entries,
        if (location != null) 'lat': location.latitude,
        if (location != null) 'lng': location.longitude,
        'names': {
          'fajr': l10n.fajr,
          'sunrise': l10n.sunrise,
          'dhuhr': l10n.dhuhr,
          'asr': l10n.asr,
          'maghrib': l10n.maghrib,
          'isha': l10n.isha,
        },
      });
    } catch (e) {
      debugPrint('WidgetNative.syncPrayerWidget: $e');
    }
  }
}
