import 'package:flutter/foundation.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';

import '../models/location_data.dart';
import '../models/prayer_times_model.dart';

/// Offline prayer times via [muslim_data_flutter]
/// (fixed tables when available, otherwise calculated).
class PrayerService {
  PrayerService({MuslimRepository? repository})
      : _repo = repository ?? MuslimRepository();

  final MuslimRepository _repo;

  static const _attribute = PrayerAttribute(
    calculationMethod: CalculationMethod.mwl,
    asrMethod: AsrMethod.hanafi,
    higherLatitudeMethod: HigherLatitudeMethod.angleBased,
  );

  /// Returns today's (or [date]'s) prayer times for [location].
  Future<DailyPrayerTimes> getTimes({
    required LocationData location,
    DateTime? date,
  }) async {
    final day = date ?? DateTime.now();
    final muslimLocation = await _resolveMuslimLocation(location);

    final prayer = await _repo.getPrayerTimes(
      location: muslimLocation,
      date: day,
      attribute: _attribute,
      useFixedPrayer: true,
    );

    if (prayer == null) {
      throw StateError(
        'muslim_data_flutter returned no prayer times for '
        '${muslimLocation.name} (${muslimLocation.latitude}, '
        '${muslimLocation.longitude})',
      );
    }

    debugPrint(
      'PrayerService: muslim_data OK for ${_dayKey(day)} '
      '(fixed=${muslimLocation.hasFixedPrayerTime})',
    );

    return DailyPrayerTimes(
      date: DateTime(day.year, day.month, day.day),
      fajr: prayer.fajr,
      sunrise: prayer.sunrise,
      dhuhr: prayer.dhuhr,
      asr: prayer.asr,
      maghrib: prayer.maghrib,
      isha: prayer.isha,
    );
  }

  Future<Location> _resolveMuslimLocation(LocationData data) async {
    if (data.muslimLocationId != null) {
      return Location(
        id: data.muslimLocationId!,
        name: data.cityName ?? data.cityId ?? 'City',
        latitude: data.latitude,
        longitude: data.longitude,
        countryCode: data.countryCode ?? '',
        countryName: data.countryName ?? '',
        hasFixedPrayerTime: data.hasFixedPrayerTime,
      );
    }

    // GPS / unknown city: map to nearest DB location for fixed tables.
    final nearest = await _repo.reverseGeocoder(
      latitude: data.latitude,
      longitude: data.longitude,
    );
    if (nearest != null) {
      debugPrint(
        'PrayerService: reverse geocoded → ${nearest.name}, '
        '${nearest.countryName} (fixed=${nearest.hasFixedPrayerTime})',
      );
      return nearest;
    }

    // Pure calculation fallback (no DB row).
    return Location(
      id: 0,
      name: data.cityName ?? data.cityId ?? 'GPS',
      latitude: data.latitude,
      longitude: data.longitude,
      countryCode: data.countryCode ?? '',
      countryName: data.countryName ?? '',
      hasFixedPrayerTime: false,
    );
  }

  NextPrayerInfo nextPrayerFromSchedules({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final list = today.asList;
    for (var i = 0; i < list.length; i++) {
      final entry = list[i];
      if (entry.value.isAfter(current)) {
        final previous = i == 0
            ? today.isha.subtract(const Duration(days: 1))
            : list[i - 1].value;
        return NextPrayerInfo(
          name: entry.key,
          time: entry.value,
          remaining: entry.value.difference(current),
          previousTime: previous,
        );
      }
    }
    return NextPrayerInfo(
      name: PrayerName.fajr,
      time: tomorrow.fajr,
      remaining: tomorrow.fajr.difference(current),
      previousTime: today.isha,
    );
  }

  List<DateTime> adhanTimes(DailyPrayerTimes times) => [
        times.fajr,
        times.dhuhr,
        times.asr,
        times.maghrib,
        times.isha,
      ];

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  void dispose() {}
}
