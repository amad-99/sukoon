/// One of the six displayed prayer / solar markers.
enum PrayerName { fajr, sunrise, dhuhr, asr, maghrib, isha }

/// Prayer schedule for a single civil day (AlAdhan API or local fallback).
class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime timeFor(PrayerName name) {
    switch (name) {
      case PrayerName.fajr:
        return fajr;
      case PrayerName.sunrise:
        return sunrise;
      case PrayerName.dhuhr:
        return dhuhr;
      case PrayerName.asr:
        return asr;
      case PrayerName.maghrib:
        return maghrib;
      case PrayerName.isha:
        return isha;
    }
  }

  List<MapEntry<PrayerName, DateTime>> get asList => [
        MapEntry(PrayerName.fajr, fajr),
        MapEntry(PrayerName.sunrise, sunrise),
        MapEntry(PrayerName.dhuhr, dhuhr),
        MapEntry(PrayerName.asr, asr),
        MapEntry(PrayerName.maghrib, maghrib),
        MapEntry(PrayerName.isha, isha),
      ];
}

/// Next upcoming prayer relative to [now], including tomorrow's Fajr when needed.
class NextPrayerInfo {
  const NextPrayerInfo({
    required this.name,
    required this.time,
    required this.remaining,
  });

  final PrayerName name;
  final DateTime time;
  final Duration remaining;
}

/// Ringer behaviour during auto-mute windows.
enum MuteMode { silent, vibrate }
