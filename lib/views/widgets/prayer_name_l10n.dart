import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/prayer_times_model.dart';
import '../../utils/constants.dart';

extension PrayerNameL10n on PrayerName {
  String label(AppLocalizations l10n) {
    switch (this) {
      case PrayerName.fajr:
        return l10n.fajr;
      case PrayerName.sunrise:
        return l10n.sunrise;
      case PrayerName.dhuhr:
        return l10n.dhuhr;
      case PrayerName.asr:
        return l10n.asr;
      case PrayerName.maghrib:
        return l10n.maghrib;
      case PrayerName.isha:
        return l10n.isha;
    }
  }
}

/// Localized label for known popular cities; otherwise returns [nameOrId].
String cityDisplayName(AppLocalizations l10n, String nameOrId) {
  switch (nameOrId) {
    case 'erbil':
      return l10n.cityErbil;
    case 'baghdad':
      return l10n.cityBaghdad;
    case 'basra':
      return l10n.cityBasra;
    case 'mosul':
      return l10n.cityMosul;
    case 'sulaymaniyah':
      return l10n.citySulaymaniyah;
    case 'kirkuk':
      return l10n.cityKirkuk;
    case 'najaf':
      return l10n.cityNajaf;
    case 'karbala':
      return l10n.cityKarbala;
    case 'duhok':
      return l10n.cityDuhok;
    default:
      return nameOrId;
  }
}

/// Prefer stored display name; fall back to localized popular id.
String selectedCityLabel(AppLocalizations l10n, {required String cityName, required String cityId}) {
  if (cityName.trim().isNotEmpty && cityName != cityId) {
    // Still localize short popular names when possible.
    final popular = popularCities.where((c) => c.id == cityId);
    if (popular.isNotEmpty && cityName == popular.first.name) {
      return cityDisplayName(l10n, cityId);
    }
    return cityName;
  }
  return cityDisplayName(l10n, cityId);
}

@Deprecated('Use cityDisplayName / selectedCityLabel')
String cityLabel(AppLocalizations l10n, String cityId) =>
    cityDisplayName(l10n, cityId);

String formatPrayerClock(BuildContext context, DateTime time) {
  final local = TimeOfDay.fromDateTime(time);
  return MaterialLocalizations.of(context).formatTimeOfDay(
    local,
    alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
  );
}
