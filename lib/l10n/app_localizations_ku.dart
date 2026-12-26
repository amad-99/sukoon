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
  String get quran => 'قورئان';

  @override
  String get quranLoadError => 'نەتوانرا قورئان بار بکرێت.';

  @override
  String quranContinue(int page) {
    return 'بەردەوامبوون · لاپەڕە $page';
  }

  @override
  String quranAyahCount(int count) {
    return '$count ئایەت';
  }

  @override
  String quranPageJuz(int page, int juz) {
    return 'لاپەڕە $page · جوزئی $juz';
  }

  @override
  String quranCopied(String verse) {
    return '$verse لەبەرگیرایەوە';
  }

  @override
  String get quranCopyHint => 'دەست بنێ بە هەر ئایەتێک بۆ لەبەرگرتنەوە';

  @override
  String get quranSearchHint => 'گەڕان بۆ سورەت، ئایەت، یان لاپەڕە';

  @override
  String get quranSearchEmpty => 'هیچ ئایەتێک نەدۆزرایەوە.';

  @override
  String get quranBookmarks => 'نیشانەکان';

  @override
  String get quranBookmarkEmpty => 'نیشانەی بەتاڵ';

  @override
  String quranBookmarkSaved(int page) {
    return 'نیشانە پاشەکەوت کرا · لاپەڕە $page';
  }

  @override
  String get quranBookmarkRemoved => 'نیشانە سڕایەوە';

  @override
  String quranBookmarkReplaced(int page) {
    return 'کۆنترین نیشانە گۆڕدرا · لاپەڕە $page';
  }

  @override
  String quranSearchPage(int page) {
    return 'لاپەڕە $page';
  }

  @override
  String get adhkar => 'زیکرەکان';

  @override
  String get qibla => 'قیبلە';

  @override
  String get settings => 'ڕێکخستنەکان';

  @override
  String get adhkarSubtitle =>
      'زیکرەکانی بەیان و ئێوارە و دوای نوێژ — لەگەڵ بیرخستنەوەی ڕۆژانەی هەڵبژێردراو.';

  @override
  String get adhkarMorning => 'زیکرەکانی بەیان';

  @override
  String get adhkarMorningHint => 'زیکرەکان دوای بەیانی تا کاتی خۆرهەڵاتن';

  @override
  String get adhkarEvening => 'زیکرەکانی ئێوارە';

  @override
  String get adhkarEveningHint => 'زیکرەکان لە عەسر و ئێوارەدا';

  @override
  String get adhkarAfterPrayer => 'دوای نوێژ';

  @override
  String get adhkarAfterPrayerHint => 'زیکرەکان دوای هەر نوێژێک';

  @override
  String get adhkarReminders => 'بیرخستنەوەکان';

  @override
  String get adhkarRemindersHint =>
      'بیرخستنەوەی جێگیر بۆ زیکرەکان و بیرخستنەوەی دووبارەبووەی خۆت';

  @override
  String get adhkarRemindersDescription =>
      'بیرخستنەوەی بەیان و ئێوارە و دوای نوێژ هەڵبکە یان بیکوژێنەوە. بیرخستنەوەی تایبەت زیاد بکە کە هەر ٣٠ خولەک یان هەر کاتژمێر دووبارە ببێتەوە.';

  @override
  String get adhkarRemindersEnable => 'چالاککردنی بیرخستنەوەی زیکر';

  @override
  String get adhkarFixedReminders => 'بەیان و ئێوارە و دوای نوێژ';

  @override
  String get adhkarFixedRemindersHint =>
      'ئەمانە لە لیستەکە دەمێننەوە. هەر یەکێک هەڵبکە یان بیکوژێنەوە و کاتەکەی دابنێ.';

  @override
  String get adhkarCustomReminders => 'بیرخستنەوەی تایبەت';

  @override
  String get adhkarCustomRemindersHint =>
      'هی خۆت دروست بکە. جارێک لە ڕۆژدا، هەر ٣٠ خولەک، هەر کاتژمێر، یان هەر ٢ کاتژمێر.';

  @override
  String get adhkarRemindTime => 'کات';

  @override
  String get adhkarRemindStartTime => 'لە';

  @override
  String get adhkarRemindEndTime => 'تا';

  @override
  String get adhkarRemindInterval => 'دووبارەبوونەوە';

  @override
  String get adhkarIntervalOnceDaily => 'جارێک لە ڕۆژدا';

  @override
  String get adhkarIntervalEvery30 => 'هەر ٣٠ خولەک';

  @override
  String get adhkarIntervalEveryHour => 'هەر کاتژمێر';

  @override
  String get adhkarIntervalEvery2Hours => 'هەر ٢ کاتژمێر';

  @override
  String get adhkarRemindNote => 'بە چی بیرم بهێنەوە';

  @override
  String get adhkarRemindNoteHint => 'بۆ نموونە: سبحان الله، ئایەتی کورسی…';

  @override
  String get adhkarRemindCustom => 'بیرخستنەوەی تایبەت';

  @override
  String get adhkarRemindAdd => 'زیادکردنی بیرخستنەوەی تایبەت';

  @override
  String get adhkarRemindersSaved => 'بیرخستنەوەی زیکرەکان خشتەبەندی کران';

  @override
  String get adhkarRemindersOff => 'بیرخستنەوەکان کوژاوەتەوە';

  @override
  String adhkarRemindersActive(int count) {
    return '$count بیرخستنەوە لە هەر ڕۆژدا';
  }

  @override
  String get adhkarPermissionNeeded =>
      'مۆڵەتی ئاگاداری پێویستە بۆ بیرخستنەوەی زیکر.';

  @override
  String get adhkarReset => 'ڕیسێتی ژمێرەرەکان';

  @override
  String get adhkarTapToCount => 'بۆ ژماردن پەنجە بنێ';

  @override
  String adhkarProgress(int done, int total) {
    return '$done لە $total تەواو بوو';
  }

  @override
  String adhkarRepeat(int count) {
    return '$count×';
  }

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
  String get muteOffset => 'خولەک پێش بانگ';

  @override
  String get muteOffsetHint =>
      'چەند خولەک پێش نوێژ بێدەنگ ببێت. 0 = لە کاتی بانگ.';

  @override
  String get muteDuration => 'ماوەی بێدەنگی';

  @override
  String get muteDurationHint =>
      'هەڵی بکێشە تا ٢ کاتژمێر، یان کرتە لەسەر کات بکە بۆ ماوەی دەستی (تا ٥ کاتژمێر).';

  @override
  String get fridayMuteDuration => 'ماوەی بێدەنگی نوێژی هەینی';

  @override
  String get fridayMuteDurationHint =>
      'چەند دەمێنێتەوە بێدەنگ یان لەرزین دوای نوێژی هەینی (نیوەڕۆ). جیاوازە لە نوێژەکانی تر.';

  @override
  String get saveMuteTiming => 'پاشەکەوتکردنی کاتی بێدەنگی';

  @override
  String get muteTimingSaved => 'کاتی بێدەنگی پاشەکەوت کرا';

  @override
  String get muteCustomDuration => 'ماوەی دەستی';

  @override
  String muteMinutes(int value) {
    return '$value خولەک';
  }

  @override
  String get hoursLabel => 'کاتژمێر';

  @override
  String get minutesLabel => 'خولەک';

  @override
  String get save => 'پاشەکەوت';

  @override
  String get grantNotificationPolicy => 'ڕێگەدان بە بێدەنگی خۆکار';

  @override
  String get notificationPolicyRequired =>
      'سووکوون پێویستی بە مۆڵەتی بێزارنەکردن هەیە بۆ بێدەنگ یان لەرزین لە کاتی نوێژ. ڕێگەدان دابگرە، سووکوون بدۆزەرەوە و هەڵیبکە. کاتێک دەگەڕێیتەوە، بێدەنگی خۆکار خۆی بەردەوام دەبێت.';

  @override
  String get openSettings => 'کردنەوەی ڕێکخستنەکان';

  @override
  String get mutePermissionGranted => 'مۆڵەتی بێدەنگی خۆکار ئامادەیە';

  @override
  String get mutePermissionMissing =>
      'مۆڵەتی بێدەنگی خۆکار بدە بۆ بەردەوامبوون';

  @override
  String get mutePermissionAllow => 'ڕێگەدان لەم ئەپەدا';

  @override
  String get mutePermissionContinue => 'بەردەوامبە';

  @override
  String get mutePermissionWaiting =>
      'چاوەڕوانی مۆڵەت… دوای هەڵکردنی سووکوون بگەڕێوە';

  @override
  String get mutePermissionInAppBody =>
      'ئەندرۆید تەنها دوای یەکجار ڕێگەدان بە سووکوون ڕێگە دەدات زەنگ بگۆڕدرێت. لەم هەنگاوە بمێنەرەوە — سووکوون هەڵبکە پاشان بگەڕێوە. دوای ماوەی بێدەنگی، دۆخی پێشووی دەنگ دەگەڕێتەوە.';

  @override
  String get mutePermissionStep1 => 'لەم ئەپەدا ڕێگەدان دابگرە';

  @override
  String get mutePermissionStep2 => 'سووکوون بدۆزەرەوە و سوئیچەکە هەڵبکە';

  @override
  String get mutePermissionStep3 => 'بگەڕێوە — بێدەنگی خۆکار خۆی کارا دەبێت';

  @override
  String get testMute => 'تاقیکردنەوەی بێدەنگی ئێستا';

  @override
  String get testMuteSuccess =>
      'بۆ ١٥ چرکە بێدەنگ دەبێت پاشان دۆخی پێشوو دەگەڕێتەوە';

  @override
  String get testMuteFailed =>
      'نەتوانرا زەنگ بگۆڕدرێت. سەرەتا مۆڵەتی بێدەنگی خۆکار بدە.';

  @override
  String get muteActiveNow =>
      'ئێستا بێدەنگە — دوای ماوەکە دۆخی پێشوو دەگەڕێتەوە';

  @override
  String muteNextAt(String time) {
    return 'بێدەنگی داهاتوو: $time';
  }

  @override
  String get muteRestoresPrevious =>
      'دوای هەر ماوەی بێدەنگی، سووکوون دۆخی پێشووی دەنگ دەگەڕێنێتەوە (ئاسایی / لەرزین / بێدەنگ).';

  @override
  String get batteryOptimizationTitle => 'ڕێگەدان بە بێدەنگی لە پاشبنەما';

  @override
  String get batteryOptimizationBody =>
      'لە هەندێک مۆبایل، پارێزەری باتری بێدەنگی دوا دەخات تا سووکوون دەکەیتەوە. باتری بێسنوور ڕێگەپێبدە بۆ ئەوەی «مزاحم مەبە» لە کاتی خۆیدا کار بکات.';

  @override
  String get batteryOptimizationAllow => 'ڕێگەدان بە باتری بێسنوور';

  @override
  String get batteryOptimizationMissing =>
      'باشترکردنی باتری بکوژێنەوە بۆ بێدەنگی خۆکاری متمانەپێکراو';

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
  String usingGpsLocation(String place) {
    return '$place';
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

  @override
  String get widgetDailyTitle => 'کاتەکانی نوێژی ئەمڕۆ';

  @override
  String get countryIraq => 'عێراق';

  @override
  String get countrySaudiArabia => 'عەرەبستانی سعودی';

  @override
  String get countryTurkey => 'تورکیا';

  @override
  String get countryIran => 'ئێران';

  @override
  String get countrySyria => 'سوریا';

  @override
  String get countryJordan => 'ئوردن';

  @override
  String get countryEgypt => 'میسر';

  @override
  String get countryUae => 'ئیمارات';

  @override
  String get countryKuwait => 'کوەیت';

  @override
  String get countryQatar => 'قەتەر';

  @override
  String get weekdayMonday => 'دووشەممە';

  @override
  String get weekdayTuesday => 'سێشەممە';

  @override
  String get weekdayWednesday => 'چوارشەممە';

  @override
  String get weekdayThursday => 'پێنجشەممە';

  @override
  String get weekdayFriday => 'هەینی';

  @override
  String get weekdaySaturday => 'شەممە';

  @override
  String get weekdaySunday => 'یەکشەممە';

  @override
  String get monthJanuary => 'یانایەر';

  @override
  String get monthFebruary => 'شوبات';

  @override
  String get monthMarch => 'ئازار';

  @override
  String get monthApril => 'نیسان';

  @override
  String get monthMay => 'ئایار';

  @override
  String get monthJune => 'حوزەیران';

  @override
  String get monthJuly => 'تەممووز';

  @override
  String get monthAugust => 'ئاب';

  @override
  String get monthSeptember => 'ئەیلوول';

  @override
  String get monthOctober => 'تشرینی یەکەم';

  @override
  String get monthNovember => 'تشرینی دووەم';

  @override
  String get monthDecember => 'کانونی یەکەم';

  @override
  String get hijriMuharram => 'موحەڕەم';

  @override
  String get hijriSafar => 'سەفەر';

  @override
  String get hijriRabiAwwal => 'ڕەبیعی یەکەم';

  @override
  String get hijriRabiThani => 'ڕەبیعی دووەم';

  @override
  String get hijriJumadaAwwal => 'جەمادەی یەکەم';

  @override
  String get hijriJumadaThani => 'جەمادەی دووەم';

  @override
  String get hijriRajab => 'ڕەجەب';

  @override
  String get hijriShaban => 'شەعبان';

  @override
  String get hijriRamadan => 'ڕەمەزان';

  @override
  String get hijriShawwal => 'شەووال';

  @override
  String get hijriDhulQadah => 'زولقەعدە';

  @override
  String get hijriDhulHijjah => 'زولحەججە';

  @override
  String gregorianDateLine(String weekday, int day, String month, int year) {
    return '$weekday، $day $month $year';
  }

  @override
  String hijriDateLine(int day, String month, int year) {
    return '$day $month $year ک.م';
  }

  @override
  String get quitTitle => 'دەرچوون لە سوکون؟';

  @override
  String get quitMessage => 'دەتەوێت لە ئەپەکە دەربچیت؟';

  @override
  String get quitConfirm => 'دەرچوون';

  @override
  String get quitCancel => 'پاشگەزبوونەوە';
}
