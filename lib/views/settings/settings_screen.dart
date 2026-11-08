import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../models/prayer_times_model.dart';
import '../../providers/prayer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme_id.dart';
import '../../utils/constants.dart';
import '../widgets/prayer_name_l10n.dart';
import 'city_picker_screen.dart';
import 'mute_permission_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  bool? _policyGranted;
  bool? _batteryUnrestricted;
  int? _draftOffsetMinutes;
  int? _draftDurationMinutes;
  int? _draftFridayDurationMinutes;
  bool _savingTiming = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_refreshPolicy());
      if (!mounted) return;
      final s = context.read<SettingsProvider>().settings;
      setState(() {
        _draftOffsetMinutes = s.muteOffsetMinutes;
        _draftDurationMinutes = s.muteDurationMinutes;
        _draftFridayDurationMinutes = s.fridayMuteDurationMinutes;
      });
    });
  }

  void _syncDraftsFromSettings(AppSettings s) {
    _draftOffsetMinutes ??= s.muteOffsetMinutes;
    _draftDurationMinutes ??= s.muteDurationMinutes;
    _draftFridayDurationMinutes ??= s.fridayMuteDurationMinutes;
  }

  bool _timingDirty(AppSettings s) {
    final offset = _draftOffsetMinutes ?? s.muteOffsetMinutes;
    final duration = _draftDurationMinutes ?? s.muteDurationMinutes;
    final friday =
        _draftFridayDurationMinutes ?? s.fridayMuteDurationMinutes;
    return offset != s.muteOffsetMinutes ||
        duration != s.muteDurationMinutes ||
        friday != s.fridayMuteDurationMinutes;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Only refresh the permission badge — avoid heavy reschedule while a
      // system settings screen is closing (that was crashing the sheet).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_refreshPolicy());
      });
    }
  }

  Future<void> _refreshPolicy({bool reschedule = false}) async {
    if (!mounted) return;
    try {
      final prayer = context.read<PrayerProvider>();
      final granted = await prayer.muteService.isPolicyAccessGranted;
      final battery =
          await prayer.muteService.isIgnoringBatteryOptimizations;
      if (!mounted) return;
      setState(() {
        _policyGranted = granted;
        _batteryUnrestricted = battery;
      });
      if (reschedule && granted) {
        await prayer.onAppResumed();
      }
    } catch (e) {
      debugPrint('Settings _refreshPolicy failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final prayer = context.watch<PrayerProvider>();
    final s = settings.settings;
    _syncDraftsFromSettings(s);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _SectionHeader(title: l10n.language),
          RadioGroup<String>(
            groupValue: s.languageCode,
            onChanged: (code) {
              if (code != null) settings.setLanguage(code);
            },
            child: Column(
              children: [
                RadioListTile<String>(title: Text(l10n.english), value: 'en'),
                RadioListTile<String>(title: Text(l10n.arabic), value: 'ar'),
                RadioListTile<String>(title: Text(l10n.kurdish), value: 'ku'),
              ],
            ),
          ),
          const Divider(height: 32),
          _SectionHeader(title: l10n.theme),
          RadioGroup<AppThemeId>(
            groupValue: s.themeId,
            onChanged: (id) {
              if (id != null) settings.setThemeId(id);
            },
            child: Column(
              children: [
                RadioListTile<AppThemeId>(
                  value: AppThemeId.rose,
                  title: Text(l10n.themeRose),
                  secondary: const _ThemeSwatch(
                    colors: [
                      Color(0xFFFFF5F5),
                      Color(0xFFF7D6D0),
                      Color(0xFFE2B4BD),
                      Color(0xFF4A4A4A),
                    ],
                  ),
                ),
                RadioListTile<AppThemeId>(
                  value: AppThemeId.navy,
                  title: Text(l10n.themeNavy),
                  secondary: const _ThemeSwatch(
                    colors: [
                      Color(0xFFF1EFEC),
                      Color(0xFFD4C9BE),
                      Color(0xFF123458),
                      Color(0xFF030303),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          _SectionHeader(title: l10n.location),
          SwitchListTile(
            title: Text(l10n.useGps),
            subtitle: Text(_locationSubtitle(l10n, prayer, s.useGps)),
            value: s.useGps,
            onChanged: (v) async {
              await settings.setUseGps(v);
              if (v) {
                await prayer.refresh();
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(l10n.syncLocation),
            enabled: s.useGps,
            trailing: prayer.loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            onTap: s.useGps
                ? () async {
                    await prayer.refresh();
                    if (!context.mounted) return;
                    final loc = prayer.location;
                    final msg = (loc != null && loc.isGps)
                        ? l10n.usingGpsLocation(loc.displayName)
                        : l10n.locationUnavailable;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  }
                : null,
          ),
          ListTile(
            enabled: !s.useGps,
            title: Text(l10n.selectCity),
            subtitle: Text(
              selectedCityLabel(
                l10n,
                cityName: s.cityName,
                cityId: s.cityId,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: s.useGps
                ? null
                : () => _pickCity(context, settings),
          ),
          const Divider(height: 32),
          _SectionHeader(title: l10n.autoMute),
          SwitchListTile(
            title: Text(l10n.autoMute),
            subtitle: Text(l10n.autoMuteDescription),
            value: s.autoMuteEnabled,
            onChanged: (v) => _onAutoMuteChanged(
              context,
              settings: settings,
              prayer: prayer,
              enable: v,
            ),
          ),
          if (s.autoMuteEnabled) ...[
            ListTile(
              leading: Icon(
                _policyGranted == true
                    ? Icons.verified_user_outlined
                    : Icons.warning_amber_rounded,
                color: _policyGranted == true
                    ? Colors.green.shade700
                    : Colors.orange.shade800,
              ),
              title: Text(
                _policyGranted == true
                    ? l10n.mutePermissionGranted
                    : l10n.mutePermissionMissing,
              ),
              subtitle: prayer.muteService.isMutedByUs
                  ? Text(l10n.muteActiveNow)
                  : (prayer.muteService.nextWindowStart != null
                      ? Text(
                          l10n.muteNextAt(
                            DateFormat.Hm().format(
                              prayer.muteService.nextWindowStart!,
                            ),
                          ),
                        )
                      : null),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.muteMode,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            RadioGroup<MuteMode>(
              groupValue: s.muteMode,
              onChanged: (mode) {
                if (mode != null) settings.setMuteMode(mode);
              },
              child: Column(
                children: [
                  RadioListTile<MuteMode>(
                    title: Text(l10n.silentMode),
                    value: MuteMode.silent,
                  ),
                  RadioListTile<MuteMode>(
                    title: Text(l10n.vibrateMode),
                    value: MuteMode.vibrate,
                  ),
                ],
              ),
            ),
            ListTile(
              title: Text(l10n.muteOffset),
              subtitle: Text(l10n.muteOffsetHint),
              trailing: Text(
                l10n.muteMinutes(
                  _draftOffsetMinutes ?? s.muteOffsetMinutes,
                ),
              ),
            ),
            Slider(
              value: (_draftOffsetMinutes ?? s.muteOffsetMinutes).toDouble(),
              min: 0,
              max: 60,
              divisions: 60,
              label: l10n.muteMinutes(
                _draftOffsetMinutes ?? s.muteOffsetMinutes,
              ),
              onChanged: (v) {
                setState(() => _draftOffsetMinutes = v.round());
              },
            ),
            ListTile(
              title: Text(l10n.muteDuration),
              subtitle: Text(l10n.muteDurationHint),
              trailing: Text(
                _formatDuration(
                  l10n,
                  _draftDurationMinutes ?? s.muteDurationMinutes,
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => _editCustomDuration(context),
            ),
            Slider(
              value: (_draftDurationMinutes ?? s.muteDurationMinutes)
                  .clamp(5, 120)
                  .toDouble(),
              min: 5,
              max: 120,
              divisions: 23,
              label: _formatDuration(
                l10n,
                (_draftDurationMinutes ?? s.muteDurationMinutes).clamp(5, 120),
              ),
              onChanged: (v) {
                setState(() => _draftDurationMinutes = v.round());
              },
            ),
            ListTile(
              title: Text(l10n.fridayMuteDuration),
              subtitle: Text(l10n.fridayMuteDurationHint),
              trailing: Text(
                _formatDuration(
                  l10n,
                  _draftFridayDurationMinutes ?? s.fridayMuteDurationMinutes,
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => _editCustomFridayDuration(context),
            ),
            Slider(
              value: (_draftFridayDurationMinutes ?? s.fridayMuteDurationMinutes)
                  .clamp(5, 180)
                  .toDouble(),
              min: 5,
              max: 180,
              divisions: 35,
              label: _formatDuration(
                l10n,
                (_draftFridayDurationMinutes ?? s.fridayMuteDurationMinutes)
                    .clamp(5, 180),
              ),
              onChanged: (v) {
                setState(() => _draftFridayDurationMinutes = v.round());
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: FilledButton.icon(
                onPressed: !_timingDirty(s) || _savingTiming
                    ? null
                    : () => unawaited(_saveMuteTiming(settings, prayer)),
                icon: _savingTiming
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.saveMuteTiming),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.muteRestoresPrevious,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.vibration),
              title: Text(l10n.testMute),
              onTap: () => _runMuteTest(context, prayer),
            ),
            if (_policyGranted != true)
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: Text(l10n.mutePermissionAllow),
                subtitle: Text(l10n.mutePermissionMissing),
                onTap: () async {
                  final ok = await showMutePermissionSheet(context);
                  if (!mounted) return;
                  await _refreshPolicy();
                  if (!mounted || !ok) return;
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text(l10n.mutePermissionGranted)),
                  );
                },
              ),
            if (_batteryUnrestricted != true)
              ListTile(
                leading: const Icon(Icons.battery_saver_outlined),
                title: Text(l10n.batteryOptimizationTitle),
                subtitle: Text(l10n.batteryOptimizationMissing),
                onTap: () => unawaited(_ensureBatteryUnrestricted(prayer)),
              ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _onAutoMuteChanged(
    BuildContext context, {
    required SettingsProvider settings,
    required PrayerProvider prayer,
    required bool enable,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (!enable) {
      await settings.setAutoMuteEnabled(false);
      await prayer.onAppResumed();
      return;
    }

    var granted = await prayer.muteService.isPolicyAccessGranted;
    if (!granted) {
      if (!mounted) return;
      granted = await showMutePermissionSheet(this.context);
      if (!mounted) return;
      setState(() => _policyGranted = granted);
      if (!granted) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text(l10n.mutePermissionMissing)),
        );
        return;
      }
    }

    // Exact alarms help mute fire while the app is closed (Android 12+).
    final exact = await prayer.muteService.canScheduleExactAlarms;
    if (!exact && mounted) {
      await prayer.muteService.openExactAlarmSettings();
    }

    // Needed so the mute-keeper foreground notification can show (Android 13+).
    if (Platform.isAndroid) {
      await Permission.notification.request();
    }

    // OEM battery savers often delay alarms until the app is opened.
    await _ensureBatteryUnrestricted(prayer);

    await settings.setAutoMuteEnabled(true);
    await prayer.onAppResumed();
    if (!mounted) return;
    setState(() => _policyGranted = true);
  }

  Future<void> _ensureBatteryUnrestricted(PrayerProvider prayer) async {
    final l10n = AppLocalizations.of(this.context);
    final ignoring = await prayer.muteService.isIgnoringBatteryOptimizations;
    if (!mounted) return;
    setState(() => _batteryUnrestricted = ignoring);
    if (ignoring) return;

    final go = await showDialog<bool>(
      context: this.context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.batteryOptimizationTitle),
        content: Text(l10n.batteryOptimizationBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.batteryOptimizationAllow),
          ),
        ],
      ),
    );
    if (!mounted || go != true) return;
    await prayer.muteService.requestIgnoreBatteryOptimizations();
    if (!mounted) return;
    // Give the system dialog a moment, then re-check.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final ok = await prayer.muteService.isIgnoringBatteryOptimizations;
    if (!mounted) return;
    setState(() => _batteryUnrestricted = ok);
  }

  Future<void> _runMuteTest(
    BuildContext context,
    PrayerProvider prayer,
  ) async {
    final l10n = AppLocalizations.of(context);
    final granted = await prayer.muteService.isPolicyAccessGranted;
    if (!granted) {
      if (!mounted) return;
      final allowed = await showMutePermissionSheet(this.context);
      if (!mounted) return;
      await _refreshPolicy();
      if (!mounted) return;
      if (!allowed) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text(l10n.testMuteFailed)),
        );
        return;
      }
    }

    final ok = await prayer.testMuteNow();
    if (!mounted) return;
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.testMuteSuccess : l10n.testMuteFailed),
      ),
    );
    setState(() {});
  }

  String _formatDuration(AppLocalizations l10n, int totalMinutes) {
    if (totalMinutes < 60) return l10n.muteMinutes(totalMinutes);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return l10n.hoursMinutes(hours, minutes);
  }

  Future<void> _saveMuteTiming(
    SettingsProvider settings,
    PrayerProvider prayer,
  ) async {
    final l10n = AppLocalizations.of(this.context);
    final offset = (_draftOffsetMinutes ?? settings.settings.muteOffsetMinutes)
        .clamp(0, 60);
    final duration =
        (_draftDurationMinutes ?? settings.settings.muteDurationMinutes)
            .clamp(5, 300);
    final friday = (_draftFridayDurationMinutes ??
            settings.settings.fridayMuteDurationMinutes)
        .clamp(5, 300);
    setState(() => _savingTiming = true);
    try {
      await settings.setMuteOffsetMinutes(offset);
      await settings.setMuteDurationMinutes(duration);
      await settings.setFridayMuteDurationMinutes(friday);
      await prayer.onAppResumed();
      if (!mounted) return;
      setState(() {
        _draftOffsetMinutes = offset;
        _draftDurationMinutes = duration;
        _draftFridayDurationMinutes = friday;
      });
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(content: Text(l10n.muteTimingSaved)),
      );
    } finally {
      if (mounted) setState(() => _savingTiming = false);
    }
  }

  Future<void> _editCustomFridayDuration(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final current = _draftFridayDurationMinutes ??
        context.read<SettingsProvider>().settings.fridayMuteDurationMinutes;
    final hoursCtrl = TextEditingController(text: '${current ~/ 60}');
    final minsCtrl = TextEditingController(text: '${current % 60}');

    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.fridayMuteDuration),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.fridayMuteDurationHint),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: hoursCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.hoursLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: minsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.minutesLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () {
                final hours = int.tryParse(hoursCtrl.text.trim()) ?? 0;
                final mins = int.tryParse(minsCtrl.text.trim()) ?? 0;
                Navigator.pop(ctx, (hours * 60 + mins).clamp(5, 300));
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
    hoursCtrl.dispose();
    minsCtrl.dispose();
    if (picked != null && mounted) {
      setState(() => _draftFridayDurationMinutes = picked);
    }
  }

  Future<void> _editCustomDuration(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final current =
        _draftDurationMinutes ??
        context.read<SettingsProvider>().settings.muteDurationMinutes;
    final hoursCtrl = TextEditingController(text: '${current ~/ 60}');
    final minsCtrl = TextEditingController(text: '${current % 60}');

    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.muteCustomDuration),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.muteDurationHint),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: hoursCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.hoursLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: minsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.minutesLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () {
                final h = int.tryParse(hoursCtrl.text.trim()) ?? 0;
                final m = int.tryParse(minsCtrl.text.trim()) ?? 0;
                Navigator.pop(ctx, (h * 60 + m).clamp(5, 300));
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );

    hoursCtrl.dispose();
    minsCtrl.dispose();
    if (picked != null && mounted) {
      setState(() => _draftDurationMinutes = picked);
    }
  }

  String _locationSubtitle(
    AppLocalizations l10n,
    PrayerProvider prayer,
    bool useGps,
  ) {
    if (!useGps) return l10n.manualCity;
    final loc = prayer.location;
    if (loc != null && loc.isGps) {
      return l10n.usingGpsLocation(loc.displayName);
    }
    return l10n.locationPermissionNeeded;
  }

  Future<void> _pickCity(
    BuildContext context,
    SettingsProvider settings,
  ) async {
    final selected = await Navigator.of(context).push<CityLocation>(
      MaterialPageRoute(
        builder: (_) => CityPickerScreen(
          selectedCityId: settings.settings.cityId,
        ),
      ),
    );
    if (selected != null) {
      await settings.setCity(selected);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 28,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12),
          gradient: LinearGradient(colors: colors),
        ),
      ),
    );
  }
}
