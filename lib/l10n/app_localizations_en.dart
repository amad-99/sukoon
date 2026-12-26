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
  String get quran => 'Quran';

  @override
  String get quranLoadError => 'Could not load the Quran.';

  @override
  String quranContinue(int page) {
    return 'Continue reading · page $page';
  }

  @override
  String quranAyahCount(int count) {
    return '$count ayahs';
  }

  @override
  String quranPageJuz(int page, int juz) {
    return 'Page $page · Juz $juz';
  }

  @override
  String quranCopied(String verse) {
    return 'Copied $verse';
  }

  @override
  String get quranCopyHint => 'Tap any verse to copy it';

  @override
  String get quranSearchHint => 'Search surah, verse, or page';

  @override
  String get quranSearchEmpty => 'No verses found.';

  @override
  String get quranBookmarks => 'Bookmarks';

  @override
  String get quranBookmarkEmpty => 'Empty bookmark';

  @override
  String quranBookmarkSaved(int page) {
    return 'Bookmark saved · page $page';
  }

  @override
  String get quranBookmarkRemoved => 'Bookmark removed';

  @override
  String quranBookmarkReplaced(int page) {
    return 'Oldest bookmark replaced · page $page';
  }

  @override
  String quranSearchPage(int page) {
    return 'Page $page';
  }

  @override
  String get adhkar => 'Adhkar';

  @override
  String get qibla => 'Qibla';

  @override
  String get settings => 'Settings';

  @override
  String get adhkarSubtitle =>
      'Morning, evening, and after-prayer remembrances — with optional daily reminders.';

  @override
  String get adhkarMorning => 'Morning Adhkar';

  @override
  String get adhkarMorningHint => 'Adhkar after Fajr until sunrise time';

  @override
  String get adhkarEvening => 'Evening Adhkar';

  @override
  String get adhkarEveningHint => 'Adhkar in the late afternoon and evening';

  @override
  String get adhkarAfterPrayer => 'After Prayer';

  @override
  String get adhkarAfterPrayerHint => 'Remembrances after each salah';

  @override
  String get adhkarReminders => 'Reminders';

  @override
  String get adhkarRemindersHint =>
      'Fixed adhkar reminders plus your own repeating ones';

  @override
  String get adhkarRemindersDescription =>
      'Turn morning, evening, and after-prayer reminders on or off. Add custom reminders that can repeat every 30 minutes or every hour.';

  @override
  String get adhkarRemindersEnable => 'Enable adhkar reminders';

  @override
  String get adhkarFixedReminders => 'Morning, evening & after prayer';

  @override
  String get adhkarFixedRemindersHint =>
      'These stay in the list. Switch each one on or off, and set its time.';

  @override
  String get adhkarCustomReminders => 'Custom reminders';

  @override
  String get adhkarCustomRemindersHint =>
      'Create your own. Choose once a day, every 30 minutes, every hour, or every 2 hours.';

  @override
  String get adhkarRemindTime => 'Time';

  @override
  String get adhkarRemindStartTime => 'From';

  @override
  String get adhkarRemindEndTime => 'Until';

  @override
  String get adhkarRemindInterval => 'Repeat';

  @override
  String get adhkarIntervalOnceDaily => 'Once a day';

  @override
  String get adhkarIntervalEvery30 => 'Every 30 minutes';

  @override
  String get adhkarIntervalEveryHour => 'Every hour';

  @override
  String get adhkarIntervalEvery2Hours => 'Every 2 hours';

  @override
  String get adhkarRemindNote => 'What to remind me';

  @override
  String get adhkarRemindNoteHint =>
      'e.g. Say SubhanAllah, read Ayat al-Kursi…';

  @override
  String get adhkarRemindCustom => 'Custom reminder';

  @override
  String get adhkarRemindAdd => 'Add custom reminder';

  @override
  String get adhkarRemindersSaved => 'Adhkar reminders scheduled';

  @override
  String get adhkarRemindersOff => 'Reminders are off';

  @override
  String adhkarRemindersActive(int count) {
    return '$count reminders scheduled each day';
  }

  @override
  String get adhkarPermissionNeeded =>
      'Notification permission is needed for adhkar reminders.';

  @override
  String get adhkarReset => 'Reset counters';

  @override
  String get adhkarTapToCount => 'Tap to count';

  @override
  String adhkarProgress(int done, int total) {
    return '$done of $total completed';
  }

  @override
  String adhkarRepeat(int count) {
    return '$count×';
  }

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
  String get muteOffset => 'Minutes before Adhan';

  @override
  String get muteOffsetHint =>
      'How early mute starts before prayer. 0 = at Adhan time.';

  @override
  String get muteDuration => 'Mute duration';

  @override
  String get muteDurationHint =>
      'Slide up to 2 hours, or tap the time to set a custom length (up to 5 hours).';

  @override
  String get fridayMuteDuration => 'Friday noon mute duration';

  @override
  String get fridayMuteDurationHint =>
      'How long to stay silent or vibrate after Friday (Jumu\'ah) noon prayer. Separate from other prayers.';

  @override
  String get saveMuteTiming => 'Save mute timing';

  @override
  String get muteTimingSaved => 'Mute timing saved';

  @override
  String get muteCustomDuration => 'Custom duration';

  @override
  String muteMinutes(int value) {
    return '$value min';
  }

  @override
  String get hoursLabel => 'Hours';

  @override
  String get minutesLabel => 'Minutes';

  @override
  String get save => 'Save';

  @override
  String get grantNotificationPolicy => 'Allow Auto-Mute';

  @override
  String get notificationPolicyRequired =>
      'Sukoon needs Do Not Disturb access to mute or vibrate at prayer time. Tap Allow, find Sukoon in the list, and turn it ON. When you return, Auto-Mute continues automatically.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get mutePermissionGranted => 'Auto-Mute permission is ready';

  @override
  String get mutePermissionMissing => 'Allow Auto-Mute permission to continue';

  @override
  String get mutePermissionAllow => 'Allow in this app';

  @override
  String get mutePermissionContinue => 'Continue';

  @override
  String get mutePermissionWaiting =>
      'Waiting for permission… return here after enabling Sukoon';

  @override
  String get mutePermissionInAppBody =>
      'Android only lets apps change the ringer after you allow Sukoon once. You stay in this flow — enable Sukoon in the list, then come back. After the mute period ends, your previous sound mode is restored.';

  @override
  String get mutePermissionStep1 => 'Tap Allow in this app';

  @override
  String get mutePermissionStep2 => 'Find Sukoon and turn the switch ON';

  @override
  String get mutePermissionStep3 =>
      'Return here — Auto-Mute turns on by itself';

  @override
  String get testMute => 'Test mute now';

  @override
  String get testMuteSuccess =>
      'Muted for 15 seconds, then restores your previous sound mode';

  @override
  String get testMuteFailed =>
      'Could not change ringer. Allow Auto-Mute permission first.';

  @override
  String get muteActiveNow =>
      'Muted now — will restore previous mode after the period';

  @override
  String muteNextAt(String time) {
    return 'Next mute: $time';
  }

  @override
  String get muteRestoresPrevious =>
      'After each mute period, Sukoon restores your previous sound mode (Normal / Vibrate / Silent).';

  @override
  String get batteryOptimizationTitle => 'Allow background mute';

  @override
  String get batteryOptimizationBody =>
      'On some phones, battery savers delay mute until you open Sukoon. Allow unrestricted battery so Do Not Disturb works on time.';

  @override
  String get batteryOptimizationAllow => 'Allow unrestricted battery';

  @override
  String get batteryOptimizationMissing =>
      'Turn off battery optimization for reliable Auto-Mute';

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
  String usingGpsLocation(String place) {
    return '$place';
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

  @override
  String get widgetDailyTitle => 'Today\'s prayer times';

  @override
  String get countryIraq => 'Iraq';

  @override
  String get countrySaudiArabia => 'Saudi Arabia';

  @override
  String get countryTurkey => 'Turkey';

  @override
  String get countryIran => 'Iran';

  @override
  String get countrySyria => 'Syria';

  @override
  String get countryJordan => 'Jordan';

  @override
  String get countryEgypt => 'Egypt';

  @override
  String get countryUae => 'UAE';

  @override
  String get countryKuwait => 'Kuwait';

  @override
  String get countryQatar => 'Qatar';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String get hijriMuharram => 'Muharram';

  @override
  String get hijriSafar => 'Safar';

  @override
  String get hijriRabiAwwal => 'Rabiʻ al-Awwal';

  @override
  String get hijriRabiThani => 'Rabiʻ al-Thani';

  @override
  String get hijriJumadaAwwal => 'Jumada al-Awwal';

  @override
  String get hijriJumadaThani => 'Jumada al-Thani';

  @override
  String get hijriRajab => 'Rajab';

  @override
  String get hijriShaban => 'Shaʻban';

  @override
  String get hijriRamadan => 'Ramadan';

  @override
  String get hijriShawwal => 'Shawwal';

  @override
  String get hijriDhulQadah => 'Dhu al-Qiʻdah';

  @override
  String get hijriDhulHijjah => 'Dhu al-Hijjah';

  @override
  String gregorianDateLine(String weekday, int day, String month, int year) {
    return '$weekday, $day $month $year';
  }

  @override
  String hijriDateLine(int day, String month, int year) {
    return '$day $month $year AH';
  }

  @override
  String get quitTitle => 'Quit Sukoon?';

  @override
  String get quitMessage => 'Do you want to exit the app?';

  @override
  String get quitConfirm => 'Quit';

  @override
  String get quitCancel => 'Cancel';
}
