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
  String get qibla => 'القبلة';

  @override
  String get settings => 'الإعدادات';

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
  String get muteOffset => 'إزاحة التشغيل (دقائق)';

  @override
  String get muteOffsetHint => 'سالب = قبل الأذان، موجب = بعده';

  @override
  String get muteDuration => 'مدة الاستمرار (دقائق)';

  @override
  String get grantNotificationPolicy => 'منح إذن سياسة الإشعارات';

  @override
  String get notificationPolicyRequired =>
      'يتطلب أندرويد إذن سياسة الإشعارات لتغيير وضع الرنين.';

  @override
  String get openSettings => 'فتح الإعدادات';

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
  String usingGpsLocation(String lat, String lng) {
    return 'GPS: $lat, $lng';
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
}
