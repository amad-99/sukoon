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

  /// Fills [cityName] / country from nearest muslim_data place (offline).
  Future<LocationData> resolvePlaceName(LocationData data) async {
    if (data.cityName != null && data.cityName!.trim().isNotEmpty) {
      return data;
    }

    final nearest = await _repo.reverseGeocoder(
      latitude: data.latitude,
      longitude: data.longitude,
    );
    if (nearest == null) return data;

    debugPrint(
      'PrayerService: reverse geocoded → ${nearest.name}, '
      '${nearest.countryName} (fixed=${nearest.hasFixedPrayerTime})',
    );

    return data.copyWith(
      cityName: nearest.name,
      countryCode: nearest.countryCode,
      countryName: nearest.countryName,
      muslimLocationId: nearest.id,
      hasFixedPrayerTime: nearest.hasFixedPrayerTime,
    );
  }

  Future<Location> _resolveMuslimLocation(LocationData data) async {
    final enriched = await resolvePlaceName(data);

    if (enriched.muslimLocationId != null) {
      return Location(
        id: enriched.muslimLocationId!,
        name: enriched.cityName ?? enriched.cityId ?? 'City',
        latitude: enriched.latitude,
        longitude: enriched.longitude,
        countryCode: enriched.countryCode ?? '',
        countryName: enriched.countryName ?? '',
        hasFixedPrayerTime: enriched.hasFixedPrayerTime,
      );
    }

    // Pure calculation fallback (no DB row).
    return Location(
      id: 0,
      name: enriched.cityName ?? enriched.cityId ?? 'GPS',
      latitude: enriched.latitude,
      longitude: enriched.longitude,
      countryCode: enriched.countryCode ?? '',
      countryName: enriched.countryName ?? '',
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
