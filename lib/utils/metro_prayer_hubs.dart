import 'dart:math' as math;

import 'constants.dart';

/// Iraqi city hub whose prayer timetable is used for nearby towns/suburbs
/// (e.g. Tasluja → Sulaymaniyah).
class MetroPrayerHub {
  const MetroPrayerHub({
    required this.cityId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    required this.searchNames,
  });

  final String cityId;
  final String name;
  final double latitude;
  final double longitude;

  /// Places within this distance of the hub use this city's prayer times.
  final double radiusKm;

  /// Names to try in muslim_data (English / alternate spellings).
  final List<String> searchNames;
}

/// GPS prayer snapping for every Iraqi city in [popularCities].
///
/// When several hubs overlap, the **nearest** hub wins.
class MetroPrayerHubs {
  MetroPrayerHubs._();

  /// Larger metros get a wider catch; close neighbours stay tighter so they
  /// don't swallow each other (Fallujah/Ramadi, Zakho/Duhok, Ranya/Koya, …).
  static const _radiusKmById = <String, double>{
    'baghdad': 50,
    'basra': 45,
    'mosul': 45,
    'erbil': 45,
    'sulaymaniyah': 45,
    'kirkuk': 40,
    'najaf': 35,
    'karbala': 30,
    'duhok': 30,
    'zakho': 25,
    'ramadi': 30,
    'fallujah': 25,
    'tikrit': 35,
    'samarra': 30,
    'kut': 40,
    'amarah': 40,
    'nasiriyah': 40,
    'diwaniyah': 30,
    'hillah': 30,
    'halabja': 30,
    'ranya': 25,
    'koya': 25,
  };

  static const _extraSearchNames = <String, List<String>>{
    'sulaymaniyah': ['Sulaimaniya', 'As Sulaymaniyah', 'سليمانية'],
    'erbil': ['Irbil', 'Arbil', 'أربيل'],
    'baghdad': ['Bagdad', 'بغداد'],
    'basra': ['Al Basrah', 'Basrah', 'البصرة'],
    'mosul': ['Al Mawsil', 'الموصل'],
    'kirkuk': ['Karkuk', 'كركوك'],
    'najaf': ['An Najaf', 'النجف'],
    'karbala': ['Kerbala', 'كربلاء'],
    'duhok': ['Dahuk', 'Dihok', 'دهوك'],
    'ramadi': ['Ar Ramadi', 'الرمادي'],
    'fallujah': ['Al Fallujah', 'الفلوجة'],
    'tikrit': ['Tikrit', 'تكريت'],
    'samarra': ['Samarra', 'سامراء'],
    'kut': ['Al Kut', 'الكوت'],
    'amarah': ['Amarah', 'Al Amarah', 'العمارة'],
    'nasiriyah': ['An Nasiriyah', 'الناصرية'],
    'diwaniyah': ['Ad Diwaniyah', 'Diwaniya', 'الديوانية'],
    'hillah': ['Al Hillah', 'Hilla', 'الحلة'],
    'zakho': ['Zakho', 'زاخو'],
    'halabja': ['Halabjah', 'حلبجة'],
    'ranya': ['Raniya', 'Raniyeh', 'رانية'],
    'koya': ['Koi Sanjaq', 'Koy Sanjaq', 'كويه'],
  };

  static final List<MetroPrayerHub> hubs = [
    for (final city in popularCities)
      if (city.country == 'Iraq')
        MetroPrayerHub(
          cityId: city.id,
          name: city.name,
          latitude: city.latitude,
          longitude: city.longitude,
          radiusKm: _radiusKmById[city.id] ?? 35,
          searchNames: [
            city.name,
            ...?_extraSearchNames[city.id],
          ],
        ),
  ];

  /// Nearest hub that contains [lat]/[lng], or null if outside all metros.
  static MetroPrayerHub? match(double lat, double lng) {
    MetroPrayerHub? best;
    var bestKm = double.infinity;
    for (final hub in hubs) {
      final km = distanceKm(lat, lng, hub.latitude, hub.longitude);
      if (km <= hub.radiusKm && km < bestKm) {
        best = hub;
        bestKm = km;
      }
    }
    return best;
  }

  static double distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthKm = 6371.0;
    final p = math.pi / 180.0;
    final a = 0.5 -
        math.cos((lat2 - lat1) * p) / 2 +
        math.cos(lat1 * p) *
            math.cos(lat2 * p) *
            (1 - math.cos((lon2 - lon1) * p)) /
            2;
    return 2 * earthKm * math.asin(math.sqrt(a));
  }
}
