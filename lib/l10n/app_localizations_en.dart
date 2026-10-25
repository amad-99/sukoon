// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sukoon';

  @override
  String get home => 'Home';

  @override
  String get qibla => 'Qibla';

  @override
  String get settings => 'Settings';

  @override
  String get prayerTimes => 'Prayer Times';

  @override
  String get nextPrayer => 'Next Prayer';

  @override
  String get countdown => 'Time Remaining';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeRose => 'Rose';

  @override
  String get themeNavy => 'Navy';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get kurdish => 'Kurdish (Sorani)';

  @override
  String get location => 'Location';

  @override
  String get useGps => 'Use GPS location';

  @override
  String get manualCity => 'Manual city selection';

  @override
  String get selectCity => 'Select city';

  @override
  String get searchCityHint => 'Search any city (offline)…';

  @override
  String get popularCities => 'Popular cities';

  @override
  String get searchResults => 'Search results';

  @override
  String get citySearchEmpty => 'No cities found. Try another spelling.';

  @override
  String get citySearchOffline => 'Showing popular cities.';

  @override
  String get autoMute => 'Auto-Mute / Vibrate';

  @override
  String get autoMuteDescription =>
      'Automatically silence or vibrate the phone around prayer times';

  @override
  String get muteMode => 'Mode';

  @override
  String get silentMode => 'Silent';

  @override
  String get vibrateMode => 'Vibrate';

  @override
  String get muteOffset => 'Trigger offset (minutes)';

  @override
  String get muteOffsetHint => 'Negative = before Adhan, positive = after';

  @override
  String get muteDuration => 'Hold duration (minutes)';

  @override
  String get grantNotificationPolicy => 'Grant notification policy access';

  @override
  String get notificationPolicyRequired =>
      'Android requires Notification Policy access to change ringer mode.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get locationPermissionNeeded =>
      'Location permission is needed for accurate prayer times and Qibla.';

  @override
  String get usingDefaultLocation => 'Using default location (Erbil, Iraq)';

  @override
  String get locationServiceDisabled =>
      'Location is turned off. Enable GPS to use your city.';

  @override
  String get locationPermissionDenied =>
      'Location permission denied. Allow location for accurate times.';

  @override
  String get locationPermissionDeniedForever =>
      'Location permission blocked. Open app settings to allow it.';

  @override
  String get locationTimeout =>
      'Could not get GPS fix. Check signal or pick a city manually.';

  @override
  String get locationUnavailable => 'GPS unavailable. Using fallback location.';

  @override
  String usingGpsLocation(String lat, String lng) {
    return 'GPS: $lat, $lng';
  }

  @override
  String usingCityLocation(String city) {
    return 'City: $city';
  }

  @override
  String get syncLocation => 'Sync location';

  @override
  String get enableLocation => 'Enable location';

  @override
  String get qiblaDirection => 'Qibla Direction';

  @override
  String get pointToKaaba => 'Point your phone toward the Kaaba';

  @override
  String get compassUnavailable => 'Compass sensor unavailable on this device';

  @override
  String get bearing => 'Bearing';

  @override
  String degrees(String value) {
    return '$value°';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get cityErbil => 'Erbil';

  @override
  String get cityBaghdad => 'Baghdad';

  @override
  String get cityBasra => 'Basra';

  @override
  String get cityMosul => 'Mosul';

  @override
  String get citySulaymaniyah => 'Sulaymaniyah';

  @override
  String get cityKirkuk => 'Kirkuk';

  @override
  String get cityNajaf => 'Najaf';

  @override
  String get cityKarbala => 'Karbala';

  @override
  String get cityDuhok => 'Duhok';

  @override
  String get today => 'Today';

  @override
  String get currentLocation => 'Current location';
}
