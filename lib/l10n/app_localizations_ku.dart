// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kurdish (`ku`).
class AppLocalizationsKu extends AppLocalizations {
  AppLocalizationsKu([String locale = 'ku']) : super(locale);

  @override
  String get appName => 'سوکوون';

  @override
  String get home => 'سەرەکی';

  @override
  String get qibla => 'قیبلە';

  @override
  String get settings => 'ڕێکخستنەکان';

  @override
  String get prayerTimes => 'کاتەکانی نوێژ';

  @override
  String get nextPrayer => 'نوێژی داهاتوو';

  @override
  String get countdown => 'کاتی ماوە';

  @override
  String get fajr => 'بەیانی';

  @override
  String get sunrise => 'خۆرهەڵاتن';

  @override
  String get dhuhr => 'نیوەڕۆ';

  @override
  String get asr => 'عەسر';

  @override
  String get maghrib => 'مەغریب';

  @override
  String get isha => 'عیشا';

  @override
  String get language => 'زمان';

  @override
  String get theme => 'ڕووکار';

  @override
  String get themeRose => 'گوڵاوی';

  @override
  String get themeNavy => 'شینی تاریک';

  @override
  String get english => 'ئینگلیزی';

  @override
  String get arabic => 'عەرەبی';

  @override
  String get kurdish => 'کوردی (سۆرانی)';

  @override
  String get location => 'شوێن';

  @override
  String get useGps => 'بەکارهێنانی شوێنی GPS';

  @override
  String get manualCity => 'هەڵبژاردنی شار بە دەستی';

  @override
  String get selectCity => 'شار هەڵبژێرە';

  @override
  String get searchCityHint => 'گەڕان بۆ هەر شارێک (بەبێ ئینتەرنێت)…';

  @override
  String get popularCities => 'شارە بەناوبانگەکان';

  @override
  String get searchResults => 'ئەنجامەکانی گەڕان';

  @override
  String get citySearchEmpty =>
      'هیچ شارێک نەدۆزرایەوە. نووسینێکی تر تاقی بکەرەوە.';

  @override
  String get citySearchOffline => 'شارە بەناوبانگەکان پیشان بدرێن.';

  @override
  String get autoMute => 'بێدەنگ / لەرزین خۆکار';

  @override
  String get autoMuteDescription =>
      'بێدەنگکردن یان لەرزاندنی مۆبایل خۆکارانە لە دەوری کاتی نوێژ';

  @override
  String get muteMode => 'دۆخ';

  @override
  String get silentMode => 'بێدەنگ';

  @override
  String get vibrateMode => 'لەرزین';

  @override
  String get muteOffset => 'کاتی دەستپێکردن (خولەک)';

  @override
  String get muteOffsetHint => 'نەرێنی = پێش بانگ، ئەرێنی = دوای بانگ';

  @override
  String get muteDuration => 'ماوەی بەردەوامبوون (خولەک)';

  @override
  String get grantNotificationPolicy => 'پێدانی مۆڵەتی سیاسەتی ئاگاداری';

  @override
  String get notificationPolicyRequired =>
      'ئەندرۆید پێویستی بە مۆڵەتی سیاسەتی ئاگاداری هەیە بۆ گۆڕینی دۆخی زەنگ.';

  @override
  String get openSettings => 'کردنەوەی ڕێکخستنەکان';

  @override
  String get permissionDenied => 'مۆڵەت ڕەتکرایەوە';

  @override
  String get locationPermissionNeeded =>
      'مۆڵەتی شوێن پێویستە بۆ کاتی نوێژ و قیبلەی ورد.';

  @override
  String get usingDefaultLocation =>
      'بەکارهێنانی شوێنی بنەڕەتی (هەولێر، عێراق)';

  @override
  String get locationServiceDisabled =>
      'شوێن کوژاوەتەوە. GPS هەڵبکە بۆ شارەکەت.';

  @override
  String get locationPermissionDenied =>
      'مۆڵەتی شوێن ڕەتکرایەوە. ڕێگە بدە بۆ کاتی ورد.';

  @override
  String get locationPermissionDeniedForever =>
      'مۆڵەتی شوێن قەدەغەیە. ڕێکخستنی ئەپ بکەرەوە.';

  @override
  String get locationTimeout =>
      'GPS نەدۆزرایەوە. سیگناڵ بپشکنە یان شار هەڵبژێرە.';

  @override
  String get locationUnavailable => 'GPS بەردەست نییە. شوێنی جێگرەوە بەکاردێت.';

  @override
  String usingGpsLocation(String lat, String lng) {
    return 'GPS: $lat, $lng';
  }

  @override
  String usingCityLocation(String city) {
    return 'شار: $city';
  }

  @override
  String get syncLocation => 'هاوکاتکردنی شوێن';

  @override
  String get enableLocation => 'چالاککردنی شوێن';

  @override
  String get qiblaDirection => 'ئاڕاستەی قیبلە';

  @override
  String get pointToKaaba => 'مۆبایلەکەت بەرەو کەعبە ئاراستە بکە';

  @override
  String get compassUnavailable => 'هەستەوەری قیبلەنەما لەم ئامێرەدا نییە';

  @override
  String get bearing => 'ئاڕاستە';

  @override
  String degrees(String value) {
    return '$value°';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hoursک $minutesخ';
  }

  @override
  String get loading => 'بارکردن…';

  @override
  String get errorGeneric => 'هەڵەیەک ڕوویدا';

  @override
  String get retry => 'هەوڵدانەوە';

  @override
  String get cityErbil => 'هەولێر';

  @override
  String get cityBaghdad => 'بەغدا';

  @override
  String get cityBasra => 'بەسرە';

  @override
  String get cityMosul => 'موسڵ';

  @override
  String get citySulaymaniyah => 'سلێمانی';

  @override
  String get cityKirkuk => 'کەرکووک';

  @override
  String get cityNajaf => 'نەجەف';

  @override
  String get cityKarbala => 'کەربەلا';

  @override
  String get cityDuhok => 'دهۆک';

  @override
  String get today => 'ئەمڕۆ';

  @override
  String get currentLocation => 'شوێنی ئێستا';
}
