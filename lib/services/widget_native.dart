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

  /// Persist today + full tomorrow so overnight Isha→Fajr works without opening the app.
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
        for (final day in [today, tomorrow])
          for (final e in day.asList)
            {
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
      });
    } catch (e) {
      debugPrint('WidgetNative.syncPrayerWidget: $e');
    }
  }
}
