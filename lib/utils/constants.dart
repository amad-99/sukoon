/// Shared constants for Sukoon (offline Islamic utility app).
class AppConstants {
  AppConstants._();

  /// Kaaba / Mecca coordinates for Qibla bearing.
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  /// Default fallback: Erbil, Iraq (when GPS is unavailable).
  static const double defaultLatitude = 36.1911;
  static const double defaultLongitude = 44.0092;
  static const String defaultCityId = 'erbil';
  static const String defaultCityName = 'Erbil';

  static const String prefLanguage = 'language_code';
  static const String prefThemeId = 'theme_id';
  static const String prefUseGps = 'use_gps';
  static const String prefCityId = 'city_id';
  static const String prefCityName = 'city_name';
  static const String prefCityLat = 'city_lat';
  static const String prefCityLng = 'city_lng';
  static const String prefMuslimLocationId = 'muslim_location_id';
  static const String prefCountryCode = 'country_code';
  static const String prefCountryName = 'country_name';
  static const String prefHasFixedPrayer = 'has_fixed_prayer';
  static const String prefAutoMute = 'auto_mute_enabled';
  static const String prefMuteMode = 'mute_mode'; // silent | vibrate
  static const String prefMuteOffset = 'mute_offset_minutes'; // legacy signed
  static const String prefMuteBefore = 'mute_before_minutes';
  static const String prefMuteDuration = 'mute_duration_minutes';
  static const String prefFridayMuteDuration = 'friday_mute_duration_minutes';
  static const String prefMuteActive = 'mute_active_by_us';
  static const String prefMutePreviousMode = 'mute_previous_ringer_mode';
  static const String prefMuteScheduleJson = 'mute_schedule_json';
  static const String prefLastGpsLat = 'last_gps_lat';
  static const String prefLastGpsLng = 'last_gps_lng';
  static const String prefAdhkarRemindersEnabled = 'adhkar_reminders_enabled';
  static const String prefAdhkarReminderSlots = 'adhkar_reminder_slots_json';
  // Legacy keys (migrated once into [prefAdhkarReminderSlots]).
  static const String prefAdhkarRemindersPerDay = 'adhkar_reminders_per_day';
  static const String prefLastQuranPage = 'last_quran_page';
  static const String prefQuranBookmarks = 'quran_bookmarks';
  static const String prefAdhkarRemindMorning = 'adhkar_remind_morning';
  static const String prefAdhkarRemindEvening = 'adhkar_remind_evening';
  static const String prefAdhkarRemindAfterPrayer = 'adhkar_remind_after_prayer';
}

/// A place the user can select for prayer-time calculation.
class CityLocation {
  const CityLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country = '',
    this.countryCode = '',
    this.displayName,
    this.muslimLocationId,
    this.hasFixedPrayerTime = false,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String countryCode;

  /// Full label (e.g. "Sulaymaniyah, Iraq").
  final String? displayName;

  /// muslim_data_flutter DB id when from offline search.
  final int? muslimLocationId;
  final bool hasFixedPrayerTime;

  String get label {
    if (displayName != null && displayName!.isNotEmpty) return displayName!;
    if (country.isEmpty) return name;
    return '$name, $country';
  }
}

/// Offline quick picks when the network city search is unavailable.
const List<CityLocation> popularCities = [
  CityLocation(id: 'erbil', name: 'Erbil', latitude: 36.1911, longitude: 44.0092, country: 'Iraq'),
  CityLocation(id: 'baghdad', name: 'Baghdad', latitude: 33.3152, longitude: 44.3661, country: 'Iraq'),
  CityLocation(id: 'basra', name: 'Basra', latitude: 30.5085, longitude: 47.7804, country: 'Iraq'),
  CityLocation(id: 'mosul', name: 'Mosul', latitude: 36.3489, longitude: 43.1577, country: 'Iraq'),
  CityLocation(id: 'sulaymaniyah', name: 'Sulaymaniyah', latitude: 35.5610, longitude: 45.4300, country: 'Iraq'),
  CityLocation(id: 'kirkuk', name: 'Kirkuk', latitude: 35.4681, longitude: 44.3922, country: 'Iraq'),
  CityLocation(id: 'najaf', name: 'Najaf', latitude: 32.0000, longitude: 44.3333, country: 'Iraq'),
  CityLocation(id: 'karbala', name: 'Karbala', latitude: 32.6160, longitude: 44.0240, country: 'Iraq'),
  CityLocation(id: 'duhok', name: 'Duhok', latitude: 36.8670, longitude: 42.9880, country: 'Iraq'),
  CityLocation(id: 'ramadi', name: 'Ramadi', latitude: 33.4250, longitude: 43.2990, country: 'Iraq'),
  CityLocation(id: 'fallujah', name: 'Fallujah', latitude: 33.3500, longitude: 43.7830, country: 'Iraq'),
  CityLocation(id: 'tikrit', name: 'Tikrit', latitude: 34.5960, longitude: 43.6780, country: 'Iraq'),
  CityLocation(id: 'samarra', name: 'Samarra', latitude: 34.2000, longitude: 43.8700, country: 'Iraq'),
  CityLocation(id: 'kut', name: 'Kut', latitude: 32.5050, longitude: 45.8200, country: 'Iraq'),
  CityLocation(id: 'amarah', name: 'Amarah', latitude: 31.8400, longitude: 47.1400, country: 'Iraq'),
  CityLocation(id: 'nasiriyah', name: 'Nasiriyah', latitude: 31.0400, longitude: 46.2600, country: 'Iraq'),
  CityLocation(id: 'diwaniyah', name: 'Diwaniyah', latitude: 31.9900, longitude: 44.9300, country: 'Iraq'),
  CityLocation(id: 'hillah', name: 'Hillah', latitude: 32.4800, longitude: 44.4300, country: 'Iraq'),
  CityLocation(id: 'zakho', name: 'Zakho', latitude: 37.1480, longitude: 42.6870, country: 'Iraq'),
  CityLocation(id: 'halabja', name: 'Halabja', latitude: 35.1780, longitude: 45.9860, country: 'Iraq'),
  CityLocation(id: 'ranya', name: 'Ranya', latitude: 36.2550, longitude: 44.8830, country: 'Iraq'),
  CityLocation(id: 'koya', name: 'Koya', latitude: 36.0820, longitude: 44.6280, country: 'Iraq'),
  CityLocation(id: 'makkah', name: 'Makkah', latitude: 21.4225, longitude: 39.8262, country: 'Saudi Arabia'),
  CityLocation(id: 'madinah', name: 'Madinah', latitude: 24.4672, longitude: 39.6024, country: 'Saudi Arabia'),
  CityLocation(id: 'riyadh', name: 'Riyadh', latitude: 24.7136, longitude: 46.6753, country: 'Saudi Arabia'),
  CityLocation(id: 'jeddah', name: 'Jeddah', latitude: 21.4858, longitude: 39.1925, country: 'Saudi Arabia'),
  CityLocation(id: 'dubai', name: 'Dubai', latitude: 25.2048, longitude: 55.2708, country: 'UAE'),
  CityLocation(id: 'abu_dhabi', name: 'Abu Dhabi', latitude: 24.4539, longitude: 54.3773, country: 'UAE'),
  CityLocation(id: 'doha', name: 'Doha', latitude: 25.2854, longitude: 51.5310, country: 'Qatar'),
  CityLocation(id: 'kuwait_city', name: 'Kuwait City', latitude: 29.3759, longitude: 47.9774, country: 'Kuwait'),
  CityLocation(id: 'amman', name: 'Amman', latitude: 31.9539, longitude: 35.9106, country: 'Jordan'),
  CityLocation(id: 'damascus', name: 'Damascus', latitude: 33.5138, longitude: 36.2765, country: 'Syria'),
  CityLocation(id: 'aleppo', name: 'Aleppo', latitude: 36.2021, longitude: 37.1343, country: 'Syria'),
  CityLocation(id: 'beirut', name: 'Beirut', latitude: 33.8938, longitude: 35.5018, country: 'Lebanon'),
  CityLocation(id: 'istanbul', name: 'Istanbul', latitude: 41.0082, longitude: 28.9784, country: 'Turkey'),
  CityLocation(id: 'ankara', name: 'Ankara', latitude: 39.9334, longitude: 32.8597, country: 'Turkey'),
  CityLocation(id: 'tehran', name: 'Tehran', latitude: 35.6892, longitude: 51.3890, country: 'Iran'),
  CityLocation(id: 'cairo', name: 'Cairo', latitude: 30.0444, longitude: 31.2357, country: 'Egypt'),
  CityLocation(id: 'alexandria', name: 'Alexandria', latitude: 31.2001, longitude: 29.9187, country: 'Egypt'),
  CityLocation(id: 'istanbul_tr', name: 'Bursa', latitude: 40.1885, longitude: 29.0610, country: 'Turkey'),
  CityLocation(id: 'london', name: 'London', latitude: 51.5074, longitude: -0.1278, country: 'United Kingdom'),
  CityLocation(id: 'paris', name: 'Paris', latitude: 48.8566, longitude: 2.3522, country: 'France'),
  CityLocation(id: 'berlin', name: 'Berlin', latitude: 52.5200, longitude: 13.4050, country: 'Germany'),
  CityLocation(id: 'stockholm', name: 'Stockholm', latitude: 59.3293, longitude: 18.0686, country: 'Sweden'),
  CityLocation(id: 'toronto', name: 'Toronto', latitude: 43.6532, longitude: -79.3832, country: 'Canada'),
  CityLocation(id: 'new_york', name: 'New York', latitude: 40.7128, longitude: -74.0060, country: 'United States'),
  CityLocation(id: 'kuala_lumpur', name: 'Kuala Lumpur', latitude: 3.1390, longitude: 101.6869, country: 'Malaysia'),
  CityLocation(id: 'jakarta', name: 'Jakarta', latitude: -6.2088, longitude: 106.8456, country: 'Indonesia'),
  CityLocation(id: 'karachi', name: 'Karachi', latitude: 24.8607, longitude: 67.0011, country: 'Pakistan'),
  CityLocation(id: 'lahore', name: 'Lahore', latitude: 31.5204, longitude: 74.3587, country: 'Pakistan'),
  CityLocation(id: 'islamabad', name: 'Islamabad', latitude: 33.6844, longitude: 73.0479, country: 'Pakistan'),
  CityLocation(id: 'delhi', name: 'Delhi', latitude: 28.7041, longitude: 77.1025, country: 'India'),
];

/// Backward-compatible alias used by older call sites.
const List<CityLocation> iraqiCities = popularCities;
