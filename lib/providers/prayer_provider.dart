import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/location_data.dart';
import '../models/prayer_times_model.dart';
import '../services/location_service.dart';
import '../services/mute_service.dart';
import '../services/prayer_service.dart';
import '../services/widget_native.dart';
import 'settings_provider.dart';

/// Owns location resolution, prayer times, countdown, and mute scheduling.
class PrayerProvider extends ChangeNotifier {
  PrayerProvider({
    required SettingsProvider settingsProvider,
    LocationService? locationService,
    PrayerService? prayerService,
    MuteService? muteService,
  })  : _settings = settingsProvider,
        _locationService = locationService ?? LocationService(),
        _prayerService = prayerService ?? PrayerService(),
        _muteService = muteService ?? MuteService() {
    _settings.addListener(_onSettingsChanged);
  }

  final SettingsProvider _settings;
  final LocationService _locationService;
  final PrayerService _prayerService;
  final MuteService _muteService;

  LocationData? _location;
  DailyPrayerTimes? _today;
  DailyPrayerTimes? _tomorrow;
  NextPrayerInfo? _next;
  bool _loading = false;
  String? _error;
  bool _usedFallback = false;
  LocationFailure _locationFailure = LocationFailure.none;
  Timer? _ticker;
  DateTime? _lastMuteSync;
  bool _muteSyncInFlight = false;
  bool _refreshInFlight = false;

  LocationData? get location => _location;
  DailyPrayerTimes? get today => _today;
  NextPrayerInfo? get next => _next;
  bool get loading => _loading;
  String? get error => _error;
  bool get usedFallback => _usedFallback;
  LocationFailure get locationFailure => _locationFailure;
  MuteService get muteService => _muteService;
  LocationService get locationService => _locationService;

  Future<void> init() async {
    _startTicker();
    await refresh();
    // Fresh GPS after UI is ready — never blocks splash.
    unawaited(_refreshGpsInBackground());
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Stop the 1s UI/mute ticker while the app is in the background.
  void onAppPaused() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _onSettingsChanged() {
    unawaited(refresh());
  }

  Future<void> refresh() async {
    if (_refreshInFlight) return;
    _refreshInFlight = true;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final s = _settings.settings;
      final resolved = await _locationService.resolve(
        useGps: s.useGps,
        cityId: s.cityId,
        cityName: s.cityName,
        cityLatitude: s.cityLatitude,
        cityLongitude: s.cityLongitude,
        muslimLocationId: s.muslimLocationId,
        countryCode: s.countryCode,
        countryName: s.countryName,
        hasFixedPrayerTime: s.hasFixedPrayerTime,
      );

      _locationFailure = resolved.failure;
      _usedFallback = s.useGps && !resolved.usedGps;
      final place = await _prayerService.resolvePlaceName(resolved.location);
      _location = place;

      final muslimLocation = _prayerService.toMuslimLocation(place);
      final now = DateTime.now();
      final results = await Future.wait([
        _prayerService.getTimes(
          location: place,
          date: now,
          muslimLocation: muslimLocation,
        ),
        _prayerService.getTimes(
          location: place,
          date: now.add(const Duration(days: 1)),
          muslimLocation: muslimLocation,
        ),
      ]);
      final today = results[0];
      final tomorrow = results[1];

      _today = today;
      _tomorrow = tomorrow;
      _next = _prayerService.nextPrayerFromSchedules(
        today: today,
        tomorrow: tomorrow,
      );
      await Future.wait([_syncWidget(), _rescheduleMute()]);
    } catch (e) {
      _error = e.toString();
      debugPrint('PrayerProvider.refresh error: $e');
    } finally {
      _loading = false;
      _refreshInFlight = false;
      notifyListeners();
    }
  }

  Future<void> _refreshGpsInBackground() async {
    if (!_settings.settings.useGps) return;
    final gps = await _locationService.tryRefreshGpsQuietly();
    if (gps == null || !gps.usedGps) return;
    final current = _location;
    if (current != null &&
        (current.latitude - gps.location.latitude).abs() < 0.002 &&
        (current.longitude - gps.location.longitude).abs() < 0.002) {
      return;
    }
    await refresh();
  }

  Future<void> openLocationSettings() =>
      _locationService.openLocationSettings();

  Future<void> openAppSettings() => _locationService.openAppSettings();

  void _tick() {
    if (_location == null || _today == null || _tomorrow == null) return;
    final previousName = _next?.name;
    final previousRemainingSec = _next?.remaining.inSeconds;
    _next = _prayerService.nextPrayerFromSchedules(
      today: _today!,
      tomorrow: _tomorrow!,
    );
    final now = DateTime.now();
    if (_today!.date.day != now.day ||
        _today!.date.month != now.month ||
        _today!.date.year != now.year) {
      unawaited(refresh());
      return;
    }
    if (previousName == PrayerName.isha && _next?.name == PrayerName.fajr) {
      // Crossed into tomorrow's Fajr while still holding yesterday's tables.
      unawaited(refresh());
      return;
    }

    // Mute sync used to run every second and flood the platform channel → UI freeze.
    final needsMute =
        _settings.settings.autoMuteEnabled || _muteService.isMutedByUs;
    if (needsMute &&
        !_muteSyncInFlight &&
        (_lastMuteSync == null ||
            now.difference(_lastMuteSync!) >= const Duration(seconds: 30))) {
      _lastMuteSync = now;
      unawaited(_syncMuteThrottled());
    }

    // Skip rebuilds if the visible countdown second did not change.
    if (previousName == _next?.name &&
        previousRemainingSec == _next?.remaining.inSeconds) {
      return;
    }
    notifyListeners();
  }

  /// Call when the app returns to foreground (e.g. after DND permission screen).
  Future<void> onAppResumed() async {
    _startTicker();
    _tick();
    await refresh();
  }

  /// Immediate mute test (verifies Do Not Disturb / policy access).
  Future<bool> testMuteNow() async {
    final mode = _settings.settings.muteMode;
    return _muteService.startTest(mode: mode);
  }

  Future<void> _syncMuteThrottled() async {
    if (_muteSyncInFlight) return;
    _muteSyncInFlight = true;
    try {
      await _muteService.sync(DateTime.now());
    } finally {
      _muteSyncInFlight = false;
    }
  }

  Future<void> _syncWidget() async {
    final place = _location;
    final today = _today;
    if (place == null || today == null) return;

    // Widgets only store what we push. Today+tomorrow goes stale after ~1 night
    // past Isha; push a 14-day horizon so they keep working without reopening.
    try {
      final muslimLocation = _prayerService.toMuslimLocation(place);
      final start = DateTime(today.date.year, today.date.month, today.date.day);
      final futures = <Future<DailyPrayerTimes>>[
        Future.value(today),
      ];
      for (var i = 1; i < WidgetNative.scheduleHorizonDays; i++) {
        futures.add(
          _prayerService.getTimes(
            location: place,
            date: start.add(Duration(days: i)),
            muslimLocation: muslimLocation,
          ),
        );
      }
      final days = await Future.wait(futures);
      await WidgetNative.syncPrayerWidget(
        languageCode: _settings.languageCode,
        days: days,
        location: place,
      );
    } catch (e) {
      debugPrint('PrayerProvider._syncWidget failed: $e');
      // Fall back to whatever we already have in memory.
      if (_tomorrow != null) {
        await WidgetNative.syncPrayerWidget(
          languageCode: _settings.languageCode,
          days: [today, _tomorrow!],
          location: place,
        );
      }
    }
  }

  Future<void> _rescheduleMute() async {
    if (_today == null || _tomorrow == null) return;
    final s = _settings.settings;
    await _muteService.reschedule(
      today: _today!,
      tomorrow: _tomorrow!,
      enabled: s.autoMuteEnabled,
      muteMode: s.muteMode,
      // Settings store minutes *before* Adhan; mute service uses signed offset.
      offsetMinutes: -s.muteOffsetMinutes,
      durationMinutes: s.muteDurationMinutes,
      fridayDurationMinutes: s.fridayMuteDurationMinutes,
    );
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    _ticker?.cancel();
    _muteService.dispose();
    _prayerService.dispose();
    super.dispose();
  }
}
