import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/adhkar_reminder.dart';
import '../models/app_settings.dart';
import '../models/prayer_times_model.dart';
import '../services/adhkar_notification_service.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_id.dart';
import '../utils/constants.dart';

/// Language, location mode, and auto-mute preferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({
    PreferencesService? preferences,
    AdhkarNotificationService? adhkarNotifications,
  })  : _preferences = preferences ?? PreferencesService(),
        _adhkarNotifications =
            adhkarNotifications ?? AdhkarNotificationService();

  final PreferencesService _preferences;
  final AdhkarNotificationService _adhkarNotifications;
  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _loaded;
  bool get isRtl => _settings.isRtl;
  String get languageCode => _settings.languageCode;
  AdhkarNotificationService get adhkarNotifications => _adhkarNotifications;

  Future<void> load() async {
    _settings = await _preferences.load();
    AppColors.apply(_settings.themeId);
    _loaded = true;
    notifyListeners();
    unawaited(_syncAdhkarReminders());
  }

  Future<void> _persist() async {
    await _preferences.save(_settings);
    notifyListeners();
  }

  Future<void> _syncAdhkarReminders() async {
    try {
      await _adhkarNotifications.syncFromSettings(
        _settings,
        languageCode: _settings.languageCode,
      );
    } catch (e) {
      debugPrint('Adhkar reminder sync failed: $e');
    }
  }

  Future<void> setLanguage(String code) async {
    if (_settings.languageCode == code) return;
    _settings = _settings.copyWith(languageCode: code);
    await _persist();
    unawaited(_syncAdhkarReminders());
  }

  Future<void> setThemeId(AppThemeId id) async {
    if (_settings.themeId == id) return;
    _settings = _settings.copyWith(themeId: id);
    AppColors.apply(id);
    await _persist();
  }

  Future<void> setUseGps(bool value) async {
    _settings = _settings.copyWith(useGps: value);
    await _persist();
  }

  Future<void> setCity(CityLocation city) async {
    _settings = _settings.copyWith(
      cityId: city.id,
      cityName: city.label,
      cityLatitude: city.latitude,
      cityLongitude: city.longitude,
      muslimLocationId: city.muslimLocationId,
      clearMuslimLocationId: city.muslimLocationId == null,
      countryCode: city.countryCode.isNotEmpty ? city.countryCode : 'IQ',
      countryName: city.country.isNotEmpty ? city.country : city.label,
      hasFixedPrayerTime: city.hasFixedPrayerTime,
      useGps: false,
    );
    await _persist();
  }

  Future<void> setCityId(String cityId) async {
    final match = popularCities.where((c) => c.id == cityId);
    final city = match.isNotEmpty ? match.first : popularCities.first;
    await setCity(city);
  }

  Future<void> setAutoMuteEnabled(bool value) async {
    _settings = _settings.copyWith(autoMuteEnabled: value);
    await _persist();
  }

  Future<void> setMuteMode(MuteMode mode) async {
    _settings = _settings.copyWith(muteMode: mode);
    await _persist();
  }

  /// Minutes before Adhan when mute starts (0 = at Adhan).
  Future<void> setMuteOffsetMinutes(int minutes) async {
    _settings = _settings.copyWith(muteOffsetMinutes: minutes.clamp(0, 60));
    await _persist();
  }

  /// How long mute stays on after it starts (5 min … 5 hours).
  Future<void> setMuteDurationMinutes(int minutes) async {
    _settings = _settings.copyWith(muteDurationMinutes: minutes.clamp(5, 300));
    await _persist();
  }

  /// Friday noon (Jumu'ah) mute length (5 min … 5 hours).
  Future<void> setFridayMuteDurationMinutes(int minutes) async {
    _settings = _settings.copyWith(
      fridayMuteDurationMinutes: minutes.clamp(5, 300),
    );
    await _persist();
  }

  Future<void> setAdhkarRemindersEnabled(bool value) async {
    _settings = _settings.copyWith(adhkarRemindersEnabled: value);
    await _persist();
    await _syncAdhkarReminders();
  }

  Future<void> setAdhkarReminderConfig(
    AdhkarReminderConfig config, {
    bool rescheduleNotifications = true,
    bool notify = true,
  }) async {
    _settings = _settings.copyWith(adhkarReminderConfig: config);
    await _preferences.save(_settings);
    if (notify) notifyListeners();
    if (rescheduleNotifications) {
      await _syncAdhkarReminders();
    }
  }

  Future<void> updateFixedMorning(FixedAdhkarReminder value) async {
    await setAdhkarReminderConfig(
      _settings.adhkarReminderConfig.copyWith(morning: value),
    );
  }

  Future<void> updateFixedEvening(FixedAdhkarReminder value) async {
    await setAdhkarReminderConfig(
      _settings.adhkarReminderConfig.copyWith(evening: value),
    );
  }

  Future<void> updateFixedAfterPrayer(FixedAdhkarReminder value) async {
    await setAdhkarReminderConfig(
      _settings.adhkarReminderConfig.copyWith(afterPrayer: value),
    );
  }

  Future<void> upsertCustomAdhkarReminder(
    CustomAdhkarReminder reminder, {
    bool rescheduleNotifications = true,
    bool notify = true,
  }) async {
    final list = [..._settings.adhkarReminderConfig.custom];
    final index = list.indexWhere((c) => c.id == reminder.id);
    if (index >= 0) {
      list[index] = reminder;
    } else if (list.length < AdhkarReminderConfig.maxCustom) {
      list.add(reminder);
    }
    await setAdhkarReminderConfig(
      _settings.adhkarReminderConfig.copyWith(custom: list),
      rescheduleNotifications: rescheduleNotifications,
      notify: notify,
    );
  }

  Future<void> removeCustomAdhkarReminder(String id) async {
    final list = [..._settings.adhkarReminderConfig.custom]
      ..removeWhere((c) => c.id == id);
    await setAdhkarReminderConfig(
      _settings.adhkarReminderConfig.copyWith(custom: list),
    );
  }
}
