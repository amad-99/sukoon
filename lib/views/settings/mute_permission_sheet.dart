import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/prayer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';

/// In-app Do Not Disturb access flow. Android still opens the system allow-list
/// (required by OS), then this sheet waits and finishes automatically.
Future<bool> showMutePermissionSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => const _MutePermissionSheet(),
  );
  return result == true;
}

class _MutePermissionSheet extends StatefulWidget {
  const _MutePermissionSheet();

  @override
  State<_MutePermissionSheet> createState() => _MutePermissionSheetState();
}

class _MutePermissionSheetState extends State<_MutePermissionSheet>
    with WidgetsBindingObserver {
  bool _waiting = false;
  bool _granted = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_check());
  }

  @override
  void dispose() {
    _poll?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_check(finishIfGranted: true));
    }
  }

  Future<void> _check({bool finishIfGranted = false}) async {
    final granted =
        await context.read<PrayerProvider>().muteService.isPolicyAccessGranted;
    if (!mounted) return;
    setState(() {
      _granted = granted;
      if (granted) _waiting = false;
    });
    if (granted && finishIfGranted) {
      await _finishSuccess();
    }
  }

  Future<void> _finishSuccess() async {
    final settings = context.read<SettingsProvider>();
    final prayer = context.read<PrayerProvider>();
    if (!settings.settings.autoMuteEnabled) {
      await settings.setAutoMuteEnabled(true);
    }
    await prayer.onAppResumed();
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _allowFromApp() async {
    setState(() => _waiting = true);
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_check(finishIfGranted: true));
    });
    await context.read<PrayerProvider>().muteService.openNotificationPolicySettings();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.grantNotificationPolicy,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.mutePermissionInAppBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceMuted,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 16),
          _Step(number: '1', text: l10n.mutePermissionStep1),
          _Step(number: '2', text: l10n.mutePermissionStep2),
          _Step(number: '3', text: l10n.mutePermissionStep3),
          const SizedBox(height: 18),
          if (_granted)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.mutePermissionGranted)),
                ],
              ),
            )
          else if (_waiting)
            Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.mutePermissionWaiting)),
              ],
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _granted ? () => unawaited(_finishSuccess()) : _allowFromApp,
            icon: Icon(_granted ? Icons.check : Icons.shield_outlined),
            label: Text(
              _granted ? l10n.mutePermissionContinue : l10n.mutePermissionAllow,
            ),
          ),
          if (!_granted) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
