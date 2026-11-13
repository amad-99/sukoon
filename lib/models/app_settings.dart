import '../theme/app_theme_id.dart';
import '../utils/constants.dart';
import 'adhkar_reminder.dart';
import 'prayer_times_model.dart';

/// Persisted user preferences for language, theme, location, and auto-mute.
class AppSettings {
  const AppSettings({
    this.languageCode = 'en',
    this.themeId = AppThemeId.navy,
    this.useGps = true,
    this.cityId = AppConstants.defaultCityId,
    this.cityName = AppConstants.defaultCityName,
    this.cityLatitude = AppConstants.defaultLatitude,
    this.cityLongitude = AppConstants.defaultLongitude,
    this.muslimLocationId,
    this.countryCode = 'IQ',
    this.countryName = 'Iraq',
    this.hasFixedPrayerTime = false,
    this.autoMuteEnabled = false,
    this.muteMode = MuteMode.silent,
    this.muteOffsetMinutes = 0, // minutes before Adhan
    this.muteDurationMinutes = 20,
    this.fridayMuteDurationMinutes = 60,
    this.adhkarRemindersEnabled = false,
    this.adhkarReminders = const [],
  });

  final String languageCode;
  final AppThemeId themeId;
  final bool useGps;
  final String cityId;
  final String cityName;
  final double cityLatitude;
  final double cityLongitude;
  final int? muslimLocationId;
  final String countryCode;
  final String countryName;
  final bool hasFixedPrayerTime;
  final bool autoMuteEnabled;
  final MuteMode muteMode;
  final int muteOffsetMinutes;
  final int muteDurationMinutes;

  /// Mute length for Friday noon (Jumu'ah / Dhuhr) only.
  final int fridayMuteDurationMinutes;

  /// Local notifications that nudge the user to recite adhkar.
  final bool adhkarRemindersEnabled;

  /// User-defined reminder times + focus (empty → use defaults when enabling).
  final List<AdhkarReminderSlot> adhkarReminders;

  bool get isRtl => languageCode == 'ar' || languageCode == 'ku';

  List<AdhkarReminderSlot> get effectiveAdhkarReminders =>
      adhkarReminders.isEmpty ? AdhkarReminderSlot.defaults() : adhkarReminders;

  AppSettings copyWith({
    String? languageCode,
    AppThemeId? themeId,
    bool? useGps,
    String? cityId,
    String? cityName,
    double? cityLatitude,
    double? cityLongitude,
    int? muslimLocationId,
    bool clearMuslimLocationId = false,
    String? countryCode,
    String? countryName,
    bool? hasFixedPrayerTime,
    bool? autoMuteEnabled,
    MuteMode? muteMode,
    int? muteOffsetMinutes,
    int? muteDurationMinutes,
    int? fridayMuteDurationMinutes,
    bool? adhkarRemindersEnabled,
    List<AdhkarReminderSlot>? adhkarReminders,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeId: themeId ?? this.themeId,
      useGps: useGps ?? this.useGps,
      cityId: cityId ?? this.cityId,
      cityName: cityName ?? this.cityName,
      cityLatitude: cityLatitude ?? this.cityLatitude,
      cityLongitude: cityLongitude ?? this.cityLongitude,
      muslimLocationId: clearMuslimLocationId
          ? null
          : (muslimLocationId ?? this.muslimLocationId),
      countryCode: countryCode ?? this.countryCode,
      countryName: countryName ?? this.countryName,
      hasFixedPrayerTime: hasFixedPrayerTime ?? this.hasFixedPrayerTime,
      autoMuteEnabled: autoMuteEnabled ?? this.autoMuteEnabled,
      muteMode: muteMode ?? this.muteMode,
      muteOffsetMinutes: muteOffsetMinutes ?? this.muteOffsetMinutes,
      muteDurationMinutes: muteDurationMinutes ?? this.muteDurationMinutes,
      fridayMuteDurationMinutes:
          fridayMuteDurationMinutes ?? this.fridayMuteDurationMinutes,
      adhkarRemindersEnabled:
          adhkarRemindersEnabled ?? this.adhkarRemindersEnabled,
      adhkarReminders: adhkarReminders ?? this.adhkarReminders,
    );
  }
}
