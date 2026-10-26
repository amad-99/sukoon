/// Geographic position used for prayer times and Qibla.
class LocationData {
  const LocationData({
    required this.latitude,
    required this.longitude,
    this.cityId,
    this.cityName,
    this.countryCode,
    this.countryName,
    this.muslimLocationId,
    this.hasFixedPrayerTime = false,
    this.isGps = false,
  });

  final double latitude;
  final double longitude;

  /// App-level id string (popular city id or `muslim_<id>`).
  final String? cityId;
  final String? cityName;
  final String? countryCode;
  final String? countryName;

  /// Row id from muslim_data_flutter DB (enables fixed prayer tables).
  final int? muslimLocationId;
  final bool hasFixedPrayerTime;

  /// True when coordinates came from the device GPS.
  final bool isGps;

  /// Human-readable place label (city[, country] or coordinates fallback).
  String get displayName {
    final city = cityName?.trim();
    final country = countryName?.trim();
    if (city != null && city.isNotEmpty) {
      if (country != null && country.isNotEmpty && country != city) {
        return '$city, $country';
      }
      return city;
    }
    return '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)}';
  }

  LocationData copyWith({
    double? latitude,
    double? longitude,
    String? cityId,
    String? cityName,
    String? countryCode,
    String? countryName,
    int? muslimLocationId,
    bool? hasFixedPrayerTime,
    bool? isGps,
  }) {
    return LocationData(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityId: cityId ?? this.cityId,
      cityName: cityName ?? this.cityName,
      countryCode: countryCode ?? this.countryCode,
      countryName: countryName ?? this.countryName,
      muslimLocationId: muslimLocationId ?? this.muslimLocationId,
      hasFixedPrayerTime: hasFixedPrayerTime ?? this.hasFixedPrayerTime,
      isGps: isGps ?? this.isGps,
    );
  }
}
