import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/location_data.dart';
import '../utils/constants.dart';

/// Why GPS could not be used (for UI messaging).
enum LocationFailure {
  none,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unavailable,
}

class LocationResolveResult {
  const LocationResolveResult({
    required this.location,
    this.failure = LocationFailure.none,
  });

  final LocationData location;
  final LocationFailure failure;

  bool get usedGps => location.isGps;
  bool get isFallback => failure != LocationFailure.none;
}

/// Resolves GPS or manual city coordinates with Erbil fallback.
class LocationService {
  /// Tries last-known → fresh GPS, with clear failure reasons.
  Future<LocationResolveResult> tryGetGpsLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('LocationService: location services disabled');
        return LocationResolveResult(
          location: await _cachedGpsOrDefault(),
          failure: LocationFailure.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        debugPrint('LocationService: permission denied');
        return LocationResolveResult(
          location: await _cachedGpsOrDefault(),
          failure: LocationFailure.permissionDenied,
        );
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('LocationService: permission denied forever');
        return LocationResolveResult(
          location: await _cachedGpsOrDefault(),
          failure: LocationFailure.permissionDeniedForever,
        );
      }

      // Fast path first — never block splash/home on a slow GPS fix.
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        final data = _fromPosition(lastKnown);
        await _cacheGps(data);
        debugPrint(
          'LocationService: using last-known '
          '${data.latitude}, ${data.longitude} '
          '(fresh=${_isFreshEnough(lastKnown)})',
        );
        return LocationResolveResult(location: data);
      }

      final cached = await _readCachedGps();
      if (cached != null) {
        debugPrint(
          'LocationService: using cached GPS '
          '${cached.latitude}, ${cached.longitude}',
        );
        return LocationResolveResult(location: cached);
      }

      // Cold first launch only: short attempt, then city fallback.
      final position = await _fetchCurrentPosition();
      if (position != null) {
        final data = _fromPosition(position);
        await _cacheGps(data);
        debugPrint(
          'LocationService: using current GPS '
          '${data.latitude}, ${data.longitude}',
        );
        return LocationResolveResult(location: data);
      }

      return LocationResolveResult(
        location: defaultLocation,
        failure: LocationFailure.timeout,
      );
    } catch (e, st) {
      debugPrint('LocationService GPS error: $e\n$st');
      final cached = await _readCachedGps();
      return LocationResolveResult(
        location: cached ?? defaultLocation,
        failure: LocationFailure.unavailable,
      );
    }
  }

  Future<Position?> _fetchCurrentPosition({
    Duration timeLimit = const Duration(seconds: 4),
  }) async {
    try {
      if (Platform.isAndroid) {
        return await Geolocator.getCurrentPosition(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.low,
            distanceFilter: 0,
            // Helps on some Transsion / OEM stacks.
            forceLocationManager: true,
            timeLimit: timeLimit,
          ),
        );
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: timeLimit,
        ),
      );
    } on TimeoutException catch (e) {
      debugPrint('LocationService: getCurrentPosition timeout: $e');
      return null;
    } catch (e) {
      debugPrint('LocationService: getCurrentPosition failed: $e');
      return null;
    }
  }

  /// Background refresh — may take longer; does not block UI startup.
  Future<LocationResolveResult?> tryRefreshGpsQuietly() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final position = await _fetchCurrentPosition(
        timeLimit: const Duration(seconds: 12),
      );
      if (position == null) return null;
      final data = _fromPosition(position);
      await _cacheGps(data);
      debugPrint(
        'LocationService: background GPS refresh '
        '${data.latitude}, ${data.longitude}',
      );
      return LocationResolveResult(location: data);
    } catch (e) {
      debugPrint('LocationService: background GPS refresh failed: $e');
      return null;
    }
  }

  /// Accept last-known fixes up to 24h old for prayer-time accuracy.
  bool _isFreshEnough(Position position) {
    return DateTime.now().difference(position.timestamp) <
        const Duration(hours: 24);
  }

  LocationData _fromPosition(Position position) => LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        isGps: true,
      );

  Future<void> _cacheGps(LocationData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.prefLastGpsLat, data.latitude);
    await prefs.setDouble(AppConstants.prefLastGpsLng, data.longitude);
  }

  Future<LocationData?> _readCachedGps() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(AppConstants.prefLastGpsLat);
    final lng = prefs.getDouble(AppConstants.prefLastGpsLng);
    if (lat == null || lng == null) return null;
    return LocationData(latitude: lat, longitude: lng, isGps: true);
  }

  Future<LocationData> _cachedGpsOrDefault() async {
    return await _readCachedGps() ?? defaultLocation;
  }

  LocationData fromCityId(String cityId) {
    final city = popularCities.firstWhere(
      (c) => c.id == cityId,
      orElse: () => popularCities.first,
    );
    return LocationData(
      latitude: city.latitude,
      longitude: city.longitude,
      cityId: city.id,
      isGps: false,
    );
  }

  LocationData fromManualCity({
    required String cityId,
    required String cityName,
    required double latitude,
    required double longitude,
    int? muslimLocationId,
    String countryCode = '',
    String countryName = '',
    bool hasFixedPrayerTime = false,
  }) {
    return LocationData(
      latitude: latitude,
      longitude: longitude,
      cityId: cityId.isEmpty ? cityName : cityId,
      cityName: cityName,
      muslimLocationId: muslimLocationId,
      countryCode: countryCode,
      countryName: countryName,
      hasFixedPrayerTime: hasFixedPrayerTime,
      isGps: false,
    );
  }

  LocationData get defaultLocation => const LocationData(
        latitude: AppConstants.defaultLatitude,
        longitude: AppConstants.defaultLongitude,
        cityId: AppConstants.defaultCityId,
        cityName: AppConstants.defaultCityName,
        countryCode: 'IQ',
        countryName: 'Iraq',
        isGps: false,
      );

  Future<LocationResolveResult> resolve({
    required bool useGps,
    required String cityId,
    required String cityName,
    required double cityLatitude,
    required double cityLongitude,
    int? muslimLocationId,
    String countryCode = '',
    String countryName = '',
    bool hasFixedPrayerTime = false,
  }) async {
    final manual = fromManualCity(
      cityId: cityId,
      cityName: cityName,
      latitude: cityLatitude,
      longitude: cityLongitude,
      muslimLocationId: muslimLocationId,
      countryCode: countryCode,
      countryName: countryName,
      hasFixedPrayerTime: hasFixedPrayerTime,
    );

    if (!useGps) {
      return LocationResolveResult(location: manual);
    }

    final gps = await tryGetGpsLocation();
    if (gps.usedGps) return gps;

    // GPS failed — fall back to selected manual city.
    return LocationResolveResult(
      location: manual,
      failure: gps.failure,
    );
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
