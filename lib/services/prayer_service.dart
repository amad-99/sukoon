import 'package:flutter/foundation.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';

import '../models/location_data.dart';
import '../models/prayer_times_model.dart';
import '../utils/metro_prayer_hubs.dart';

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
  /// Pass [muslimLocation] when already resolved to avoid repeat DB lookups.
  Future<DailyPrayerTimes> getTimes({
    required LocationData location,
    DateTime? date,
    Location? muslimLocation,
  }) async {
    final day = date ?? DateTime.now();
    final place = muslimLocation ?? await _resolveMuslimLocation(location);

    final prayer = await _repo.getPrayerTimes(
      location: place,
      date: day,
      attribute: _attribute,
      useFixedPrayer: true,
    );

    if (prayer == null) {
      throw StateError(
        'muslim_data_flutter returned no prayer times for '
        '${place.name} (${place.latitude}, ${place.longitude})',
      );
    }

    debugPrint(
      'PrayerService: muslim_data OK for ${_dayKey(day)} '
      '(fixed=${place.hasFixedPrayerTime})',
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
  ///
  /// GPS inside Sulaymaniyah / Erbil / Baghdad metro borders snaps to that
  /// hub so nearby towns (e.g. Tasluja) use the same prayer timetable.
  Future<LocationData> resolvePlaceName(LocationData data) async {
    // Manual city pick keeps the user's choice; only GPS is metro-snapped.
    if (!data.isGps &&
        data.cityName != null &&
        data.cityName!.trim().isNotEmpty) {
      return data;
    }

    if (data.isGps) {
      final hub = MetroPrayerHubs.match(data.latitude, data.longitude);
      if (hub != null) {
        final hubLoc = await _lookupHubLocation(hub);
        if (hubLoc != null) {
          debugPrint(
            'PrayerService: GPS snapped to ${hub.name} metro '
            '(fixed=${hubLoc.hasFixedPrayerTime}) for prayer times',
          );
          return data.copyWith(
            cityId: hub.cityId,
            cityName: hubLoc.name,
            countryCode: hubLoc.countryCode,
            countryName: hubLoc.countryName,
            muslimLocationId: hubLoc.id,
            hasFixedPrayerTime: hubLoc.hasFixedPrayerTime,
          );
        }
      }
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

  /// Resolve the hub city row in muslim_data (prefer fixed-timetable entry).
  Future<Location?> _lookupHubLocation(MetroPrayerHub hub) async {
    final byCoords = await _repo.reverseGeocoder(
      latitude: hub.latitude,
      longitude: hub.longitude,
    );
    if (byCoords != null && byCoords.hasFixedPrayerTime) return byCoords;

    for (final name in hub.searchNames) {
      final found = await _repo.geocoder(
        countryCode: 'IQ',
        locationName: name,
      );
      if (found != null) return found;
      final matches = await _repo.searchLocations(locationName: name);
      for (final m in matches) {
        if (m.countryCode.toUpperCase() == 'IQ') return m;
      }
      if (matches.isNotEmpty) return matches.first;
    }
    return byCoords;
  }

  Future<Location> _resolveMuslimLocation(LocationData data) async {
    final enriched = await resolvePlaceName(data);
    return toMuslimLocation(enriched);
  }

  /// Builds a muslim_data [Location] from already-enriched app location data.
  Location toMuslimLocation(LocationData data) {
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
