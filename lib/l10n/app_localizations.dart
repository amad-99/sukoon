import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ku.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ku'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sukoon'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @quran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quran;

  /// No description provided for @quranLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Quran.'**
  String get quranLoadError;

  /// No description provided for @quranContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue reading · page {page}'**
  String quranContinue(int page);

  /// No description provided for @quranAyahCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ayahs'**
  String quranAyahCount(int count);

  /// No description provided for @quranPageJuz.
  ///
  /// In en, this message translates to:
  /// **'Page {page} · Juz {juz}'**
  String quranPageJuz(int page, int juz);

  /// No description provided for @quranCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {verse}'**
  String quranCopied(String verse);

  /// No description provided for @quranCopyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any verse to copy it'**
  String get quranCopyHint;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search surah, verse, or page'**
  String get quranSearchHint;

  /// No description provided for @quranSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No verses found.'**
  String get quranSearchEmpty;

  /// No description provided for @quranBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get quranBookmarks;

  /// No description provided for @quranBookmarkEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty bookmark'**
  String get quranBookmarkEmpty;

  /// No description provided for @quranBookmarkSaved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark saved · page {page}'**
  String quranBookmarkSaved(int page);

  /// No description provided for @quranBookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get quranBookmarkRemoved;

  /// No description provided for @quranBookmarkReplaced.
  ///
  /// In en, this message translates to:
  /// **'Oldest bookmark replaced · page {page}'**
  String quranBookmarkReplaced(int page);

  /// No description provided for @quranSearchPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String quranSearchPage(int page);

  /// No description provided for @adhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get adhkar;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @adhkarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening, and after-prayer remembrances — with optional daily reminders.'**
  String get adhkarSubtitle;

  /// No description provided for @adhkarMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning Adhkar'**
  String get adhkarMorning;

  /// No description provided for @adhkarMorningHint.
  ///
  /// In en, this message translates to:
  /// **'Adhkar after Fajr until sunrise time'**
  String get adhkarMorningHint;

  /// No description provided for @adhkarEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening Adhkar'**
  String get adhkarEvening;

  /// No description provided for @adhkarEveningHint.
  ///
  /// In en, this message translates to:
  /// **'Adhkar in the late afternoon and evening'**
  String get adhkarEveningHint;

  /// No description provided for @adhkarAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After Prayer'**
  String get adhkarAfterPrayer;

  /// No description provided for @adhkarAfterPrayerHint.
  ///
  /// In en, this message translates to:
  /// **'Remembrances after each salah'**
  String get adhkarAfterPrayerHint;

  /// No description provided for @adhkarReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get adhkarReminders;

  /// No description provided for @adhkarRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Fixed adhkar reminders plus your own repeating ones'**
  String get adhkarRemindersHint;

  /// No description provided for @adhkarRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Turn morning, evening, and after-prayer reminders on or off. Add custom reminders that can repeat every 30 minutes or every hour.'**
  String get adhkarRemindersDescription;

  /// No description provided for @adhkarRemindersEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable adhkar reminders'**
  String get adhkarRemindersEnable;

  /// No description provided for @adhkarFixedReminders.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening & after prayer'**
  String get adhkarFixedReminders;

  /// No description provided for @adhkarFixedRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'These stay in the list. Switch each one on or off, and set its time.'**
  String get adhkarFixedRemindersHint;

  /// No description provided for @adhkarCustomReminders.
  ///
  /// In en, this message translates to:
  /// **'Custom reminders'**
  String get adhkarCustomReminders;

  /// No description provided for @adhkarCustomRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Create your own. Choose once a day, every 30 minutes, every hour, or every 2 hours.'**
  String get adhkarCustomRemindersHint;

  /// No description provided for @adhkarRemindTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get adhkarRemindTime;

  /// No description provided for @adhkarRemindStartTime.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get adhkarRemindStartTime;

  /// No description provided for @adhkarRemindEndTime.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get adhkarRemindEndTime;

  /// No description provided for @adhkarRemindInterval.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get adhkarRemindInterval;

  /// No description provided for @adhkarIntervalOnceDaily.
  ///
  /// In en, this message translates to:
  /// **'Once a day'**
  String get adhkarIntervalOnceDaily;

  /// No description provided for @adhkarIntervalEvery30.
  ///
  /// In en, this message translates to:
  /// **'Every 30 minutes'**
  String get adhkarIntervalEvery30;

  /// No description provided for @adhkarIntervalEveryHour.
  ///
  /// In en, this message translates to:
  /// **'Every hour'**
  String get adhkarIntervalEveryHour;

  /// No description provided for @adhkarIntervalEvery2Hours.
  ///
  /// In en, this message translates to:
  /// **'Every 2 hours'**
  String get adhkarIntervalEvery2Hours;

  /// No description provided for @adhkarRemindNote.
  ///
  /// In en, this message translates to:
  /// **'What to remind me'**
  String get adhkarRemindNote;

  /// No description provided for @adhkarRemindNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Say SubhanAllah, read Ayat al-Kursi…'**
  String get adhkarRemindNoteHint;

  /// No description provided for @adhkarRemindCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom reminder'**
  String get adhkarRemindCustom;

  /// No description provided for @adhkarRemindAdd.
  ///
  /// In en, this message translates to:
  /// **'Add custom reminder'**
  String get adhkarRemindAdd;

  /// No description provided for @adhkarRemindersSaved.
  ///
  /// In en, this message translates to:
  /// **'Adhkar reminders scheduled'**
  String get adhkarRemindersSaved;

  /// No description provided for @adhkarRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get adhkarRemindersOff;

  /// No description provided for @adhkarRemindersActive.
  ///
  /// In en, this message translates to:
  /// **'{count} reminders scheduled each day'**
  String adhkarRemindersActive(int count);

  /// No description provided for @adhkarPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is needed for adhkar reminders.'**
  String get adhkarPermissionNeeded;

  /// No description provided for @adhkarReset.
  ///
  /// In en, this message translates to:
  /// **'Reset counters'**
  String get adhkarReset;

  /// No description provided for @adhkarTapToCount.
  ///
  /// In en, this message translates to:
  /// **'Tap to count'**
  String get adhkarTapToCount;

  /// No description provided for @adhkarProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} completed'**
  String adhkarProgress(int done, int total);

  /// No description provided for @adhkarRepeat.
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String adhkarRepeat(int count);

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimes;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next Prayer'**
  String get nextPrayer;

  /// No description provided for @countdown.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining'**
  String get countdown;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get themeRose;

  /// No description provided for @themeNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get themeNavy;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @kurdish.
  ///
  /// In en, this message translates to:
  /// **'Kurdish (Sorani)'**
  String get kurdish;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @useGps.
  ///
  /// In en, this message translates to:
  /// **'Use GPS location'**
  String get useGps;

  /// No description provided for @manualCity.
  ///
  /// In en, this message translates to:
  /// **'Manual city selection'**
  String get manualCity;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select city'**
  String get selectCity;

  /// No description provided for @searchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search any city (offline)…'**
  String get searchCityHint;

  /// No description provided for @popularCities.
  ///
  /// In en, this message translates to:
  /// **'Popular cities'**
  String get popularCities;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get searchResults;

  /// No description provided for @citySearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cities found. Try another spelling.'**
  String get citySearchEmpty;

  /// No description provided for @citySearchOffline.
  ///
  /// In en, this message translates to:
  /// **'Showing popular cities.'**
  String get citySearchOffline;

  /// No description provided for @autoMute.
  ///
  /// In en, this message translates to:
  /// **'Auto-Mute / Vibrate'**
  String get autoMute;

  /// No description provided for @autoMuteDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically silence or vibrate the phone around prayer times'**
  String get autoMuteDescription;

  /// No description provided for @muteMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get muteMode;

  /// No description provided for @silentMode.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get silentMode;

  /// No description provided for @vibrateMode.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get vibrateMode;

  /// No description provided for @muteOffset.
  ///
  /// In en, this message translates to:
  /// **'Minutes before Adhan'**
  String get muteOffset;

  /// No description provided for @muteOffsetHint.
  ///
  /// In en, this message translates to:
  /// **'How early mute starts before prayer. 0 = at Adhan time.'**
  String get muteOffsetHint;

  /// No description provided for @muteDuration.
  ///
  /// In en, this message translates to:
  /// **'Mute duration'**
  String get muteDuration;

  /// No description provided for @muteDurationHint.
  ///
  /// In en, this message translates to:
  /// **'Slide up to 2 hours, or tap the time to set a custom length (up to 5 hours).'**
  String get muteDurationHint;

  /// No description provided for @fridayMuteDuration.
  ///
  /// In en, this message translates to:
  /// **'Friday noon mute duration'**
  String get fridayMuteDuration;

  /// No description provided for @fridayMuteDurationHint.
  ///
  /// In en, this message translates to:
  /// **'How long to stay silent or vibrate after Friday (Jumu\'ah) noon prayer. Separate from other prayers.'**
  String get fridayMuteDurationHint;

  /// No description provided for @saveMuteTiming.
  ///
  /// In en, this message translates to:
  /// **'Save mute timing'**
  String get saveMuteTiming;

  /// No description provided for @muteTimingSaved.
  ///
  /// In en, this message translates to:
  /// **'Mute timing saved'**
  String get muteTimingSaved;

  /// No description provided for @muteCustomDuration.
  ///
  /// In en, this message translates to:
  /// **'Custom duration'**
  String get muteCustomDuration;

  /// No description provided for @muteMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String muteMinutes(int value);

  /// No description provided for @hoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hoursLabel;

  /// No description provided for @minutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutesLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @grantNotificationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Allow Auto-Mute'**
  String get grantNotificationPolicy;

  /// No description provided for @notificationPolicyRequired.
  ///
  /// In en, this message translates to:
  /// **'Sukoon needs Do Not Disturb access to mute or vibrate at prayer time. Tap Allow, find Sukoon in the list, and turn it ON. When you return, Auto-Mute continues automatically.'**
  String get notificationPolicyRequired;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @mutePermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Auto-Mute permission is ready'**
  String get mutePermissionGranted;

  /// No description provided for @mutePermissionMissing.
  ///
  /// In en, this message translates to:
  /// **'Allow Auto-Mute permission to continue'**
  String get mutePermissionMissing;

  /// No description provided for @mutePermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow in this app'**
  String get mutePermissionAllow;

  /// No description provided for @mutePermissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get mutePermissionContinue;

  /// No description provided for @mutePermissionWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for permission… return here after enabling Sukoon'**
  String get mutePermissionWaiting;

  /// No description provided for @mutePermissionInAppBody.
  ///
  /// In en, this message translates to:
  /// **'Android only lets apps change the ringer after you allow Sukoon once. You stay in this flow — enable Sukoon in the list, then come back. After the mute period ends, your previous sound mode is restored.'**
  String get mutePermissionInAppBody;

  /// No description provided for @mutePermissionStep1.
  ///
  /// In en, this message translates to:
  /// **'Tap Allow in this app'**
  String get mutePermissionStep1;

  /// No description provided for @mutePermissionStep2.
  ///
  /// In en, this message translates to:
  /// **'Find Sukoon and turn the switch ON'**
  String get mutePermissionStep2;

  /// No description provided for @mutePermissionStep3.
  ///
  /// In en, this message translates to:
  /// **'Return here — Auto-Mute turns on by itself'**
  String get mutePermissionStep3;

  /// No description provided for @testMute.
  ///
  /// In en, this message translates to:
  /// **'Test mute now'**
  String get testMute;

  /// No description provided for @testMuteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Muted for 15 seconds, then restores your previous sound mode'**
  String get testMuteSuccess;

  /// No description provided for @testMuteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change ringer. Allow Auto-Mute permission first.'**
  String get testMuteFailed;

  /// No description provided for @muteActiveNow.
  ///
  /// In en, this message translates to:
  /// **'Muted now — will restore previous mode after the period'**
  String get muteActiveNow;

  /// No description provided for @muteNextAt.
  ///
  /// In en, this message translates to:
  /// **'Next mute: {time}'**
  String muteNextAt(String time);

  /// No description provided for @muteRestoresPrevious.
  ///
  /// In en, this message translates to:
  /// **'After each mute period, Sukoon restores your previous sound mode (Normal / Vibrate / Silent).'**
  String get muteRestoresPrevious;

  /// No description provided for @batteryOptimizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow background mute'**
  String get batteryOptimizationTitle;

  /// No description provided for @batteryOptimizationBody.
  ///
  /// In en, this message translates to:
  /// **'On some phones, battery savers delay mute until you open Sukoon. Allow unrestricted battery so Do Not Disturb works on time.'**
  String get batteryOptimizationBody;

  /// No description provided for @batteryOptimizationAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow unrestricted battery'**
  String get batteryOptimizationAllow;

  /// No description provided for @batteryOptimizationMissing.
  ///
  /// In en, this message translates to:
  /// **'Turn off battery optimization for reliable Auto-Mute'**
  String get batteryOptimizationMissing;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;

  /// No description provided for @locationPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed for accurate prayer times and Qibla.'**
  String get locationPermissionNeeded;

  /// No description provided for @usingDefaultLocation.
  ///
  /// In en, this message translates to:
  /// **'Using default location (Erbil, Iraq)'**
  String get usingDefaultLocation;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Enable GPS to use your city.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Allow location for accurate times.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission blocked. Open app settings to allow it.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationTimeout.
  ///
  /// In en, this message translates to:
  /// **'Could not get GPS fix. Check signal or pick a city manually.'**
  String get locationTimeout;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS unavailable. Using fallback location.'**
  String get locationUnavailable;

  /// No description provided for @usingGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'{place}'**
  String usingGpsLocation(String place);

  /// No description provided for @usingCityLocation.
  ///
  /// In en, this message translates to:
  /// **'City: {city}'**
  String usingCityLocation(String city);

  /// No description provided for @syncLocation.
  ///
  /// In en, this message translates to:
  /// **'Sync location'**
  String get syncLocation;

  /// No description provided for @enableLocation.
  ///
  /// In en, this message translates to:
  /// **'Enable location'**
  String get enableLocation;

  /// No description provided for @qiblaDirection.
  ///
  /// In en, this message translates to:
  /// **'Qibla Direction'**
  String get qiblaDirection;

  /// No description provided for @pointToKaaba.
  ///
  /// In en, this message translates to:
  /// **'Point your phone toward the Kaaba'**
  String get pointToKaaba;

  /// No description provided for @compassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Compass sensor unavailable on this device'**
  String get compassUnavailable;

  /// No description provided for @bearing.
  ///
  /// In en, this message translates to:
  /// **'Bearing'**
  String get bearing;

  /// No description provided for @degrees.
  ///
  /// In en, this message translates to:
  /// **'{value}°'**
  String degrees(String value);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hoursMinutes(int hours, int minutes);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cityErbil.
  ///
  /// In en, this message translates to:
  /// **'Erbil'**
  String get cityErbil;

  /// No description provided for @cityBaghdad.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get cityBaghdad;

  /// No description provided for @cityBasra.
  ///
  /// In en, this message translates to:
  /// **'Basra'**
  String get cityBasra;

  /// No description provided for @cityMosul.
  ///
  /// In en, this message translates to:
  /// **'Mosul'**
  String get cityMosul;

  /// No description provided for @citySulaymaniyah.
  ///
  /// In en, this message translates to:
  /// **'Sulaymaniyah'**
  String get citySulaymaniyah;

  /// No description provided for @cityKirkuk.
  ///
  /// In en, this message translates to:
  /// **'Kirkuk'**
  String get cityKirkuk;

  /// No description provided for @cityNajaf.
  ///
  /// In en, this message translates to:
  /// **'Najaf'**
  String get cityNajaf;

  /// No description provided for @cityKarbala.
  ///
  /// In en, this message translates to:
  /// **'Karbala'**
  String get cityKarbala;

  /// No description provided for @cityDuhok.
  ///
  /// In en, this message translates to:
  /// **'Duhok'**
  String get cityDuhok;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @widgetDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prayer times'**
  String get widgetDailyTitle;

  /// No description provided for @countryIraq.
  ///
  /// In en, this message translates to:
  /// **'Iraq'**
  String get countryIraq;

  /// No description provided for @countrySaudiArabia.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySaudiArabia;

  /// No description provided for @countryTurkey.
  ///
  /// In en, this message translates to:
  /// **'Turkey'**
  String get countryTurkey;

  /// No description provided for @countryIran.
  ///
  /// In en, this message translates to:
  /// **'Iran'**
  String get countryIran;

  /// No description provided for @countrySyria.
  ///
  /// In en, this message translates to:
  /// **'Syria'**
  String get countrySyria;

  /// No description provided for @countryJordan.
  ///
  /// In en, this message translates to:
  /// **'Jordan'**
  String get countryJordan;

  /// No description provided for @countryEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get countryEgypt;

  /// No description provided for @countryUae.
  ///
  /// In en, this message translates to:
  /// **'UAE'**
  String get countryUae;

  /// No description provided for @countryKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get countryKuwait;

  /// No description provided for @countryQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get countryQatar;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @monthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get monthJanuary;

  /// No description provided for @monthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get monthFebruary;

  /// No description provided for @monthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get monthMarch;

  /// No description provided for @monthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get monthApril;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get monthJune;

  /// No description provided for @monthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get monthJuly;

  /// No description provided for @monthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get monthAugust;

  /// No description provided for @monthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get monthSeptember;

  /// No description provided for @monthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get monthOctober;

  /// No description provided for @monthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get monthNovember;

  /// No description provided for @monthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get monthDecember;

  /// No description provided for @hijriMuharram.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMuharram;

  /// No description provided for @hijriSafar.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriSafar;

  /// No description provided for @hijriRabiAwwal.
  ///
  /// In en, this message translates to:
  /// **'Rabiʻ al-Awwal'**
  String get hijriRabiAwwal;

  /// No description provided for @hijriRabiThani.
  ///
  /// In en, this message translates to:
  /// **'Rabiʻ al-Thani'**
  String get hijriRabiThani;

  /// No description provided for @hijriJumadaAwwal.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Awwal'**
  String get hijriJumadaAwwal;

  /// No description provided for @hijriJumadaThani.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Thani'**
  String get hijriJumadaThani;

  /// No description provided for @hijriRajab.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriRajab;

  /// No description provided for @hijriShaban.
  ///
  /// In en, this message translates to:
  /// **'Shaʻban'**
  String get hijriShaban;

  /// No description provided for @hijriRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriRamadan;

  /// No description provided for @hijriShawwal.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriShawwal;

  /// No description provided for @hijriDhulQadah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qiʻdah'**
  String get hijriDhulQadah;

  /// No description provided for @hijriDhulHijjah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriDhulHijjah;

  /// No description provided for @gregorianDateLine.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {day} {month} {year}'**
  String gregorianDateLine(String weekday, int day, String month, int year);

  /// No description provided for @hijriDateLine.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDateLine(int day, String month, int year);

  /// No description provided for @quitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit Sukoon?'**
  String get quitTitle;

  /// No description provided for @quitMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to exit the app?'**
  String get quitMessage;

  /// No description provided for @quitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quitConfirm;

  /// No description provided for @quitCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get quitCancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ku'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ku':
      return AppLocalizationsKu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
