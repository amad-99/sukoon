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

String countryDisplayName(
  AppLocalizations l10n, {
  String? countryCode,
  String? countryName,
}) {
  switch ((countryCode ?? '').toUpperCase()) {
    case 'IQ':
      return l10n.countryIraq;
    case 'SA':
      return l10n.countrySaudiArabia;
    case 'TR':
      return l10n.countryTurkey;
    case 'IR':
      return l10n.countryIran;
    case 'SY':
      return l10n.countrySyria;
    case 'JO':
      return l10n.countryJordan;
    case 'EG':
      return l10n.countryEgypt;
    case 'AE':
      return l10n.countryUae;
    case 'KW':
      return l10n.countryKuwait;
    case 'QA':
      return l10n.countryQatar;
    default:
      final name = countryName?.trim() ?? '';
      if (name.toLowerCase() == 'iraq') return l10n.countryIraq;
      return name;
  }
}

/// Localized "City, Country" for widgets and banners.
String localizedPlaceLabel(
  AppLocalizations l10n, {
  String? cityId,
  String? cityName,
  String? countryCode,
  String? countryName,
}) {
  final id = (cityId ?? '').trim();
  final name = (cityName ?? '').trim();

  String city;
  final byId = popularCities.where((c) => c.id == id);
  if (byId.isNotEmpty) {
    city = cityDisplayName(l10n, byId.first.id);
  } else {
    final byName = popularCities.where(
      (c) => c.name.toLowerCase() == name.toLowerCase(),
    );
    if (byName.isNotEmpty) {
      city = cityDisplayName(l10n, byName.first.id);
    } else if (name.isNotEmpty) {
      city = selectedCityLabel(l10n, cityName: name, cityId: id);
    } else if (id.isNotEmpty && !id.startsWith('muslim_')) {
      city = cityDisplayName(l10n, id);
    } else {
      city = '';
    }
  }

  final country = countryDisplayName(
    l10n,
    countryCode: countryCode,
    countryName: countryName,
  );

  if (city.isEmpty) return country;
  if (country.isEmpty || country == city) return city;
  final sep = l10n.localeName.startsWith('en') ? ', ' : '، ';
  return '$city$sep$country';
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
