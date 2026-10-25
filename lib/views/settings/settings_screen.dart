import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/prayer_times_model.dart';
import '../../providers/prayer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme_id.dart';
import '../../utils/constants.dart';
import '../widgets/prayer_name_l10n.dart';
import 'city_picker_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final prayer = context.watch<PrayerProvider>();
    final s = settings.settings;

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
                        ? l10n.usingGpsLocation(
                            loc.latitude.toStringAsFixed(4),
                            loc.longitude.toStringAsFixed(4),
                          )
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
            onChanged: (v) async {
              if (v) {
                final granted =
                    await prayer.muteService.isPolicyAccessGranted;
                if (!granted && context.mounted) {
                  final open = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.grantNotificationPolicy),
                      content: Text(l10n.notificationPolicyRequired),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(MaterialLocalizations.of(ctx)
                              .cancelButtonLabel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(l10n.openSettings),
                        ),
                      ],
                    ),
                  );
                  if (open == true) {
                    await prayer.muteService.openNotificationPolicySettings();
                  }
                }
              }
              await settings.setAutoMuteEnabled(v);
            },
          ),
          if (s.autoMuteEnabled) ...[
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
              trailing: Text('${s.muteOffsetMinutes}'),
            ),
            Slider(
              value: s.muteOffsetMinutes.toDouble(),
              min: -15,
              max: 15,
              divisions: 30,
              label: '${s.muteOffsetMinutes}',
              onChanged: (v) => settings.setMuteOffsetMinutes(v.round()),
            ),
            ListTile(
              title: Text(l10n.muteDuration),
              trailing: Text('${s.muteDurationMinutes}'),
            ),
            Slider(
              value: s.muteDurationMinutes.toDouble(),
              min: 5,
              max: 60,
              divisions: 11,
              label: '${s.muteDurationMinutes}',
              onChanged: (v) => settings.setMuteDurationMinutes(v.round()),
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: Text(l10n.grantNotificationPolicy),
              onTap: () =>
                  prayer.muteService.openNotificationPolicySettings(),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _locationSubtitle(
    AppLocalizations l10n,
    PrayerProvider prayer,
    bool useGps,
  ) {
    if (!useGps) return l10n.manualCity;
    final loc = prayer.location;
    if (loc != null && loc.isGps) {
      return l10n.usingGpsLocation(
        loc.latitude.toStringAsFixed(4),
        loc.longitude.toStringAsFixed(4),
      );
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
