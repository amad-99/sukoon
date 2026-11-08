import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/prayer_times_model.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_id.dart';
import '../utils/constants.dart';

/// Language, location mode, and auto-mute preferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({PreferencesService? preferences})
      : _preferences = preferences ?? PreferencesService();

  final PreferencesService _preferences;
  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _loaded;
  bool get isRtl => _settings.isRtl;
  String get languageCode => _settings.languageCode;

  Future<void> load() async {
    _settings = await _preferences.load();
    AppColors.apply(_settings.themeId);
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await _preferences.save(_settings);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (_settings.languageCode == code) return;
    _settings = _settings.copyWith(languageCode: code);
    await _persist();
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
}
