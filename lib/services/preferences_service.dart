import 'package:shared_preferences/shared_preferences.dart';

import '../models/adhkar_reminder.dart';
import '../models/app_settings.dart';
import '../models/prayer_times_model.dart';
import '../theme/app_theme_id.dart';
import '../utils/constants.dart';

/// Loads and persists [AppSettings] via shared_preferences.
class PreferencesService {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<AppSettings> load() async {
    await init();
    final p = _prefs!;
    final mode = p.getString(AppConstants.prefMuteMode);
    final cityId =
        p.getString(AppConstants.prefCityId) ?? AppConstants.defaultCityId;

    final popular = popularCities.where((c) => c.id == cityId);
    final fallback = popular.isNotEmpty ? popular.first : popularCities.first;

    return AppSettings(
      languageCode: p.getString(AppConstants.prefLanguage) ?? 'en',
      themeId: AppThemeIdX.fromPrefs(p.getString(AppConstants.prefThemeId)),
      useGps: p.getBool(AppConstants.prefUseGps) ?? true,
      cityId: cityId,
      cityName: p.getString(AppConstants.prefCityName) ?? fallback.name,
      cityLatitude:
          p.getDouble(AppConstants.prefCityLat) ?? fallback.latitude,
      cityLongitude:
          p.getDouble(AppConstants.prefCityLng) ?? fallback.longitude,
      muslimLocationId: p.getInt(AppConstants.prefMuslimLocationId),
      countryCode: p.getString(AppConstants.prefCountryCode) ?? 'IQ',
      countryName: p.getString(AppConstants.prefCountryName) ?? 'Iraq',
      hasFixedPrayerTime:
          p.getBool(AppConstants.prefHasFixedPrayer) ?? false,
      autoMuteEnabled: p.getBool(AppConstants.prefAutoMute) ?? false,
      muteMode: mode == 'vibrate' ? MuteMode.vibrate : MuteMode.silent,
      muteOffsetMinutes: _loadMuteBefore(p),
      muteDurationMinutes:
          (p.getInt(AppConstants.prefMuteDuration) ?? 20).clamp(5, 300),
      fridayMuteDurationMinutes:
          (p.getInt(AppConstants.prefFridayMuteDuration) ?? 60).clamp(5, 300),
      adhkarRemindersEnabled:
          p.getBool(AppConstants.prefAdhkarRemindersEnabled) ?? false,
      adhkarReminders: _loadAdhkarReminders(p),
    );
  }

  /// Minutes before Adhan. Migrates legacy signed [prefMuteOffset] once.
  int _loadMuteBefore(SharedPreferences p) {
    final modern = p.getInt(AppConstants.prefMuteBefore);
    if (modern != null) return modern.clamp(0, 60);

    final legacy = p.getInt(AppConstants.prefMuteOffset);
    if (legacy == null) return 0;
    // Legacy: negative = before, positive = after (dropped → 0).
    return legacy < 0 ? (-legacy).clamp(0, 60) : 0;
  }

  List<AdhkarReminderSlot> _loadAdhkarReminders(SharedPreferences p) {
    final raw = p.getString(AppConstants.prefAdhkarReminderSlots);
    if (raw != null && raw.isNotEmpty) {
      return AdhkarReminderSlot.decodeList(raw);
    }

    // Migrate older count + category flags into timed slots once.
    final morning = p.getBool(AppConstants.prefAdhkarRemindMorning) ?? true;
    final evening = p.getBool(AppConstants.prefAdhkarRemindEvening) ?? true;
    final after = p.getBool(AppConstants.prefAdhkarRemindAfterPrayer) ?? true;
    final slots = <AdhkarReminderSlot>[
      if (morning)
        const AdhkarReminderSlot(
          id: 'migrated_morning',
          hour: 7,
          minute: 30,
          focus: AdhkarReminderFocus.morning,
        ),
      if (after)
        const AdhkarReminderSlot(
          id: 'migrated_after',
          hour: 12,
          minute: 30,
          focus: AdhkarReminderFocus.afterPrayer,
        ),
      if (evening)
        const AdhkarReminderSlot(
          id: 'migrated_evening',
          hour: 17,
          minute: 30,
          focus: AdhkarReminderFocus.evening,
        ),
    ];
    return slots.isEmpty ? AdhkarReminderSlot.defaults() : slots;
  }

  Future<void> save(AppSettings settings) async {
    await init();
    final p = _prefs!;
    await p.setString(AppConstants.prefLanguage, settings.languageCode);
    await p.setString(AppConstants.prefThemeId, settings.themeId.prefsValue);
    await p.setBool(AppConstants.prefUseGps, settings.useGps);
    await p.setString(AppConstants.prefCityId, settings.cityId);
    await p.setString(AppConstants.prefCityName, settings.cityName);
    await p.setDouble(AppConstants.prefCityLat, settings.cityLatitude);
    await p.setDouble(AppConstants.prefCityLng, settings.cityLongitude);
    if (settings.muslimLocationId != null) {
      await p.setInt(
        AppConstants.prefMuslimLocationId,
        settings.muslimLocationId!,
      );
    } else {
      await p.remove(AppConstants.prefMuslimLocationId);
    }
    await p.setString(AppConstants.prefCountryCode, settings.countryCode);
    await p.setString(AppConstants.prefCountryName, settings.countryName);
    await p.setBool(
      AppConstants.prefHasFixedPrayer,
      settings.hasFixedPrayerTime,
    );
    await p.setBool(AppConstants.prefAutoMute, settings.autoMuteEnabled);
    await p.setString(
      AppConstants.prefMuteMode,
      settings.muteMode == MuteMode.vibrate ? 'vibrate' : 'silent',
    );
    await p.setInt(AppConstants.prefMuteBefore, settings.muteOffsetMinutes);
    await p.remove(AppConstants.prefMuteOffset);
    await p.setInt(AppConstants.prefMuteDuration, settings.muteDurationMinutes);
    await p.setInt(
      AppConstants.prefFridayMuteDuration,
      settings.fridayMuteDurationMinutes,
    );
    await p.setBool(
      AppConstants.prefAdhkarRemindersEnabled,
      settings.adhkarRemindersEnabled,
    );
    await p.setString(
      AppConstants.prefAdhkarReminderSlots,
      AdhkarReminderSlot.encodeList(settings.effectiveAdhkarReminders),
    );
  }
}
