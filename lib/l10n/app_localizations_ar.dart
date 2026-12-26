// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سُكون';

  @override
  String get home => 'الرئيسية';

  @override
  String get quran => 'القرآن';

  @override
  String get quranLoadError => 'تعذر تحميل القرآن.';

  @override
  String quranContinue(int page) {
    return 'متابعة القراءة · صفحة $page';
  }

  @override
  String quranAyahCount(int count) {
    return '$count آيات';
  }

  @override
  String quranPageJuz(int page, int juz) {
    return 'صفحة $page · جزء $juz';
  }

  @override
  String quranCopied(String verse) {
    return 'تم نسخ $verse';
  }

  @override
  String get quranCopyHint => 'اضغط على أي آية لنسخها';

  @override
  String get quranSearchHint => 'ابحث عن سورة أو آية أو صفحة';

  @override
  String get quranSearchEmpty => 'لم يتم العثور على آيات.';

  @override
  String get quranBookmarks => 'العلامات';

  @override
  String get quranBookmarkEmpty => 'علامة فارغة';

  @override
  String quranBookmarkSaved(int page) {
    return 'تم حفظ العلامة · صفحة $page';
  }

  @override
  String get quranBookmarkRemoved => 'تم حذف العلامة';

  @override
  String quranBookmarkReplaced(int page) {
    return 'تم استبدال أقدم علامة · صفحة $page';
  }

  @override
  String quranSearchPage(int page) {
    return 'صفحة $page';
  }

  @override
  String get adhkar => 'الأذكار';

  @override
  String get qibla => 'القبلة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get adhkarSubtitle =>
      'أذكار الصباح والمساء وما بعد الصلاة — مع تذكيرات اختيارية يومية.';

  @override
  String get adhkarMorning => 'أذكار الصباح';

  @override
  String get adhkarMorningHint => 'الأذكار بعد الفجر حتى وقت الشروق';

  @override
  String get adhkarEvening => 'أذكار المساء';

  @override
  String get adhkarEveningHint => 'الأذكار في العصر والمساء';

  @override
  String get adhkarAfterPrayer => 'بعد الصلاة';

  @override
  String get adhkarAfterPrayerHint => 'الأذكار بعد كل صلاة';

  @override
  String get adhkarReminders => 'التذكيرات';

  @override
  String get adhkarRemindersHint =>
      'تذكيرات ثابتة للأذكار مع تذكيراتك المتكررة';

  @override
  String get adhkarRemindersDescription =>
      'شغّل أو أوقف تذكيرات الصباح والمساء وبعد الصلاة. وأضف تذكيرات مخصصة تتكرر كل ٣٠ دقيقة أو كل ساعة.';

  @override
  String get adhkarRemindersEnable => 'تفعيل تذكيرات الأذكار';

  @override
  String get adhkarFixedReminders => 'الصباح والمساء وبعد الصلاة';

  @override
  String get adhkarFixedRemindersHint =>
      'هذه تبقى في القائمة. شغّل أو أوقف كل واحدةً وحدد وقته.';

  @override
  String get adhkarCustomReminders => 'تذكيرات مخصصة';

  @override
  String get adhkarCustomRemindersHint =>
      'أنشئ تذكيرك. مرة يومياً، كل ٣٠ دقيقة، كل ساعة، أو كل ساعتين.';

  @override
  String get adhkarRemindTime => 'الوقت';

  @override
  String get adhkarRemindStartTime => 'من';

  @override
  String get adhkarRemindEndTime => 'إلى';

  @override
  String get adhkarRemindInterval => 'التكرار';

  @override
  String get adhkarIntervalOnceDaily => 'مرة في اليوم';

  @override
  String get adhkarIntervalEvery30 => 'كل ٣٠ دقيقة';

  @override
  String get adhkarIntervalEveryHour => 'كل ساعة';

  @override
  String get adhkarIntervalEvery2Hours => 'كل ساعتين';

  @override
  String get adhkarRemindNote => 'بماذا أُذكَّر';

  @override
  String get adhkarRemindNoteHint => 'مثلاً: سبحان الله، اقرأ آية الكرسي…';

  @override
  String get adhkarRemindCustom => 'تذكير مخصص';

  @override
  String get adhkarRemindAdd => 'إضافة تذكير مخصص';

  @override
  String get adhkarRemindersSaved => 'تم جدولة تذكيرات الأذكار';

  @override
  String get adhkarRemindersOff => 'التذكيرات متوقفة';

  @override
  String adhkarRemindersActive(int count) {
    return '$count تذكيرات مجدولة كل يوم';
  }

  @override
  String get adhkarPermissionNeeded => 'يلزم إذن الإشعارات لتذكيرات الأذكار.';

  @override
  String get adhkarReset => 'إعادة العدادات';

  @override
  String get adhkarTapToCount => 'انقر للعدّ';

  @override
  String adhkarProgress(int done, int total) {
    return '$done من $total مكتمل';
  }

  @override
  String adhkarRepeat(int count) {
    return '$count×';
  }

  @override
  String get prayerTimes => 'أوقات الصلاة';

  @override
  String get nextPrayer => 'الصلاة التالية';

  @override
  String get countdown => 'الوقت المتبقي';

  @override
  String get fajr => 'الفجر';

  @override
  String get sunrise => 'الشروق';

  @override
  String get dhuhr => 'الظهر';

  @override
  String get asr => 'العصر';

  @override
  String get maghrib => 'المغرب';

  @override
  String get isha => 'العشاء';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeRose => 'وردي';

  @override
  String get themeNavy => 'كحلي';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get kurdish => 'الكردية (سوراني)';

  @override
  String get location => 'الموقع';

  @override
  String get useGps => 'استخدام موقع GPS';

  @override
  String get manualCity => 'اختيار المدينة يدوياً';

  @override
  String get selectCity => 'اختر المدينة';

  @override
  String get searchCityHint => 'ابحث عن أي مدينة (دون اتصال)…';

  @override
  String get popularCities => 'مدن شائعة';

  @override
  String get searchResults => 'نتائج البحث';

  @override
  String get citySearchEmpty => 'لم يتم العثور على مدن. جرّب كتابة أخرى.';

  @override
  String get citySearchOffline => 'عرض المدن الشائعة.';

  @override
  String get autoMute => 'كتم / اهتزاز تلقائي';

  @override
  String get autoMuteDescription =>
      'كتم الهاتف أو الاهتزاز تلقائياً حول أوقات الصلاة';

  @override
  String get muteMode => 'الوضع';

  @override
  String get silentMode => 'صامت';

  @override
  String get vibrateMode => 'اهتزاز';

  @override
  String get muteOffset => 'دقائق قبل الأذان';

  @override
  String get muteOffsetHint => 'متى يبدأ الكتم قبل الصلاة. 0 = عند الأذان.';

  @override
  String get muteDuration => 'مدة الكتم';

  @override
  String get muteDurationHint =>
      'اسحب حتى ساعتين، أو اضغط على الوقت لتحديد مدة مخصصة (حتى 5 ساعات).';

  @override
  String get fridayMuteDuration => 'مدة كتم صلاة الجمعة';

  @override
  String get fridayMuteDurationHint =>
      'كم تبقى صامتاً أو على الاهتزاز بعد صلاة الجمعة (الظهر). منفصل عن بقية الصلوات.';

  @override
  String get saveMuteTiming => 'حفظ توقيت الكتم';

  @override
  String get muteTimingSaved => 'تم حفظ توقيت الكتم';

  @override
  String get muteCustomDuration => 'مدة مخصصة';

  @override
  String muteMinutes(int value) {
    return '$value د';
  }

  @override
  String get hoursLabel => 'ساعات';

  @override
  String get minutesLabel => 'دقائق';

  @override
  String get save => 'حفظ';

  @override
  String get grantNotificationPolicy => 'السماح بالكتم التلقائي';

  @override
  String get notificationPolicyRequired =>
      'يحتاج سكون إذن عدم الإزعاج لكتم أو اهتزاز الهاتف عند الصلاة. اضغط السماح، ابحث عن سكون، وفعّله. عند العودة يكمل الكتم التلقائي وحده.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get mutePermissionGranted => 'إذن الكتم التلقائي جاهز';

  @override
  String get mutePermissionMissing => 'اسمح بإذن الكتم التلقائي للمتابعة';

  @override
  String get mutePermissionAllow => 'السماح من التطبيق';

  @override
  String get mutePermissionContinue => 'متابعة';

  @override
  String get mutePermissionWaiting => 'بانتظار الإذن… ارجع هنا بعد تفعيل سكون';

  @override
  String get mutePermissionInAppBody =>
      'أندرويد يسمح بتغيير الرنين فقط بعد السماح لسكون مرة واحدة. ابقَ في هذه الخطوة — فعّل سكون في القائمة ثم ارجع. بعد انتهاء مدة الكتم يُعاد وضع الصوت السابق.';

  @override
  String get mutePermissionStep1 => 'اضغط السماح من هذا التطبيق';

  @override
  String get mutePermissionStep2 => 'ابحث عن سكون وفعّل المفتاح';

  @override
  String get mutePermissionStep3 =>
      'ارجع هنا — يُفعَّل الكتم التلقائي تلقائياً';

  @override
  String get testMute => 'اختبار الكتم الآن';

  @override
  String get testMuteSuccess => 'كتم لمدة ١٥ ثانية ثم يعود وضع الصوت السابق';

  @override
  String get testMuteFailed =>
      'تعذر تغيير الرنين. اسمح بإذن الكتم التلقائي أولاً.';

  @override
  String get muteActiveNow => 'الكتم مفعّل الآن — سيعود الوضع السابق بعد المدة';

  @override
  String muteNextAt(String time) {
    return 'الكتم التالي: $time';
  }

  @override
  String get muteRestoresPrevious =>
      'بعد كل مدة كتم، يعيد سكون وضع الصوت السابق (عادي / اهتزاز / صامت).';

  @override
  String get batteryOptimizationTitle => 'السماح بالكتم في الخلفية';

  @override
  String get batteryOptimizationBody =>
      'في بعض الأجهزة يؤخر موفر البطارية الكتم حتى تفتح سكون. اسمح ببطارية غير مقيدة ليعمل عدم الإزعاج في الوقت المحدد.';

  @override
  String get batteryOptimizationAllow => 'السماح ببطارية غير مقيدة';

  @override
  String get batteryOptimizationMissing =>
      'أوقف تحسين البطارية لكتم تلقائي موثوق';

  @override
  String get permissionDenied => 'تم رفض الإذن';

  @override
  String get locationPermissionNeeded =>
      'إذن الموقع مطلوب لأوقات الصلاة والقبلة بدقة.';

  @override
  String get usingDefaultLocation => 'استخدام الموقع الافتراضي (أربيل، العراق)';

  @override
  String get locationServiceDisabled =>
      'خدمة الموقع مغلقة. فعّل GPS لاستخدام مدينتك.';

  @override
  String get locationPermissionDenied =>
      'تم رفض إذن الموقع. اسمح بالموقع لأوقات دقيقة.';

  @override
  String get locationPermissionDeniedForever =>
      'إذن الموقع محظور. افتح إعدادات التطبيق للسماح به.';

  @override
  String get locationTimeout =>
      'تعذر الحصول على موقع GPS. تحقق من الإشارة أو اختر مدينة يدوياً.';

  @override
  String get locationUnavailable => 'GPS غير متاح. استخدام موقع بديل.';

  @override
  String usingGpsLocation(String place) {
    return '$place';
  }

  @override
  String usingCityLocation(String city) {
    return 'المدينة: $city';
  }

  @override
  String get syncLocation => 'مزامنة الموقع';

  @override
  String get enableLocation => 'تفعيل الموقع';

  @override
  String get qiblaDirection => 'اتجاه القبلة';

  @override
  String get pointToKaaba => 'وجّه هاتفك نحو الكعبة';

  @override
  String get compassUnavailable => 'مستشعر البوصلة غير متوفر على هذا الجهاز';

  @override
  String get bearing => 'الاتجاه';

  @override
  String degrees(String value) {
    return '$value°';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hoursس $minutesد';
  }

  @override
  String get loading => 'جاري التحميل…';

  @override
  String get errorGeneric => 'حدث خطأ ما';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cityErbil => 'أربيل';

  @override
  String get cityBaghdad => 'بغداد';

  @override
  String get cityBasra => 'البصرة';

  @override
  String get cityMosul => 'الموصل';

  @override
  String get citySulaymaniyah => 'السليمانية';

  @override
  String get cityKirkuk => 'كركوك';

  @override
  String get cityNajaf => 'النجف';

  @override
  String get cityKarbala => 'كربلاء';

  @override
  String get cityDuhok => 'دهوك';

  @override
  String get today => 'اليوم';

  @override
  String get currentLocation => 'الموقع الحالي';

  @override
  String get widgetDailyTitle => 'أوقات صلاة اليوم';

  @override
  String get countryIraq => 'العراق';

  @override
  String get countrySaudiArabia => 'السعودية';

  @override
  String get countryTurkey => 'تركيا';

  @override
  String get countryIran => 'إيران';

  @override
  String get countrySyria => 'سوريا';

  @override
  String get countryJordan => 'الأردن';

  @override
  String get countryEgypt => 'مصر';

  @override
  String get countryUae => 'الإمارات';

  @override
  String get countryKuwait => 'الكويت';

  @override
  String get countryQatar => 'قطر';

  @override
  String get weekdayMonday => 'الإثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get monthJanuary => 'يناير';

  @override
  String get monthFebruary => 'فبراير';

  @override
  String get monthMarch => 'مارس';

  @override
  String get monthApril => 'أبريل';

  @override
  String get monthMay => 'مايو';

  @override
  String get monthJune => 'يونيو';

  @override
  String get monthJuly => 'يوليو';

  @override
  String get monthAugust => 'أغسطس';

  @override
  String get monthSeptember => 'سبتمبر';

  @override
  String get monthOctober => 'أكتوبر';

  @override
  String get monthNovember => 'نوفمبر';

  @override
  String get monthDecember => 'ديسمبر';

  @override
  String get hijriMuharram => 'محرم';

  @override
  String get hijriSafar => 'صفر';

  @override
  String get hijriRabiAwwal => 'ربيع الأول';

  @override
  String get hijriRabiThani => 'ربيع الآخر';

  @override
  String get hijriJumadaAwwal => 'جمادى الأولى';

  @override
  String get hijriJumadaThani => 'جمادى الآخرة';

  @override
  String get hijriRajab => 'رجب';

  @override
  String get hijriShaban => 'شعبان';

  @override
  String get hijriRamadan => 'رمضان';

  @override
  String get hijriShawwal => 'شوال';

  @override
  String get hijriDhulQadah => 'ذو القعدة';

  @override
  String get hijriDhulHijjah => 'ذو الحجة';

  @override
  String gregorianDateLine(String weekday, int day, String month, int year) {
    return '$weekday، $day $month $year';
  }

  @override
  String hijriDateLine(int day, String month, int year) {
    return '$day $month $year هـ';
  }

  @override
  String get quitTitle => 'الخروج من سكون؟';

  @override
  String get quitMessage => 'هل تريد إغلاق التطبيق؟';

  @override
  String get quitConfirm => 'خروج';

  @override
  String get quitCancel => 'إلغاء';
}
