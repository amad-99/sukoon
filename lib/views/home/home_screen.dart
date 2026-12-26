import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/prayer_times_model.dart';
import '../../providers/prayer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/location_service.dart';
import '../../theme/app_colors.dart';
import '../widgets/animated_prayer_icon.dart';
import '../widgets/date_l10n.dart';
import '../widgets/prayer_countdown_progress.dart';
import '../widgets/prayer_name_l10n.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayer = context.watch<PrayerProvider>();
    final settings = context.watch<SettingsProvider>().settings;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: _CompactHero(
              locationButton: _LocationButton(
                prayer: prayer,
                cityName: settings.cityName,
                cityId: settings.cityId,
                l10n: l10n,
              ),
              child: prayer.next == null
                  ? const SizedBox.shrink()
                  : _CountdownCard(next: prayer.next!, l10n: l10n),
            ),
          ),
          _PrayerBody(prayer: prayer, l10n: l10n),
        ],
      ),
    );
  }
}

class _PrayerBody extends StatelessWidget {
  const _PrayerBody({required this.prayer, required this.l10n});

  final PrayerProvider prayer;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (prayer.loading && prayer.today == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (prayer.error != null && prayer.today == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => prayer.refresh(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    if (prayer.today == null) return const SizedBox.shrink();

    final entries = prayer.today!.asList;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in entries)
            SizedBox(
              height: 50,
              child: _PrayerTile(
                prayer: entry.key,
                name: entry.key.label(l10n),
                time: formatPrayerClock(context, entry.value),
                isNext: prayer.next?.name == entry.key &&
                    prayer.next!.time.day == entry.value.day,
              ),
            ),
        ],
      ),
    );
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton({
    required this.prayer,
    required this.cityName,
    required this.cityId,
    required this.l10n,
  });

  final PrayerProvider prayer;
  final String cityName;
  final String cityId;
  final AppLocalizations l10n;

  String _label() {
    final needsSettings =
        prayer.locationFailure == LocationFailure.serviceDisabled ||
        prayer.locationFailure == LocationFailure.permissionDeniedForever;
    if (needsSettings) return l10n.enableLocation;
    if (prayer.loading) return l10n.loading;

    final loc = prayer.location;
    if (loc != null) {
      if (loc.isGps) {
        final place = loc.displayName;
        if (place.isNotEmpty) return place;
      } else {
        return selectedCityLabel(l10n, cityName: cityName, cityId: cityId);
      }
    }
    return l10n.syncLocation;
  }

  Future<void> _onTap() async {
    switch (prayer.locationFailure) {
      case LocationFailure.serviceDisabled:
        await prayer.openLocationSettings();
        break;
      case LocationFailure.permissionDeniedForever:
        await prayer.openAppSettings();
        break;
      case LocationFailure.permissionDenied:
      case LocationFailure.timeout:
      case LocationFailure.unavailable:
      case LocationFailure.none:
        await prayer.refresh();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final warn = prayer.usedFallback;
    return Material(
      color: AppColors.onHero.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: prayer.loading ? null : _onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (prayer.loading)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: AppColors.onHero,
                  ),
                )
              else
                Icon(
                  warn ? Icons.location_off_outlined : Icons.my_location,
                  size: 13,
                  color: AppColors.onHero,
                ),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  _label(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.onHero.withValues(alpha: 0.95),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactHero extends StatelessWidget {
  const _CompactHero({
    required this.child,
    required this.locationButton,
  });

  final Widget child;
  final Widget locationButton;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, top + 6, 16, 16),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: locationButton,
            ),
            Expanded(child: Center(child: child)),
          ],
        ),
      ),
    );
  }
}

class _CountdownCard extends StatefulWidget {
  const _CountdownCard({required this.next, required this.l10n});

  final NextPrayerInfo next;
  final AppLocalizations l10n;

  @override
  State<_CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<_CountdownCard>
    with WidgetsBindingObserver {
  Timer? _tick;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _remaining = _computeRemaining();
    _startTicker();
  }

  void _startTicker() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _computeRemaining());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!mounted) return;
      setState(() => _remaining = _computeRemaining());
      _startTicker();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _tick?.cancel();
      _tick = null;
    }
  }

  @override
  void didUpdateWidget(covariant _CountdownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.next.time != widget.next.time ||
        oldWidget.next.name != widget.next.name) {
      _remaining = _computeRemaining();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    super.dispose();
  }

  Duration _computeRemaining() {
    final rem = widget.next.time.difference(DateTime.now());
    return rem.isNegative ? Duration.zero : rem;
  }

  double _liveProgress() {
    final totalMs =
        widget.next.time.difference(widget.next.previousTime).inMilliseconds;
    if (totalMs <= 0) return 1;
    final remMs = _remaining.inMilliseconds;
    final done = 1.0 - (remMs / totalMs);
    if (done.isNaN) return 0;
    return done.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);
    final l10n = widget.l10n;

    final now = DateTime.now();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.nextPrayer}: ${widget.next.name.label(l10n)}',
          style: TextStyle(
            color: AppColors.onHero.withValues(alpha: 0.85),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}',
          style: TextStyle(
            color: AppColors.heroCountdown,
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            height: 1.05,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 10),
        PrayerCountdownProgress(progress: _liveProgress()),
        const SizedBox(height: 12),
        Text(
          formatGregorianDate(l10n, now),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onHero.withValues(alpha: 0.9),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          formatHijriDate(l10n, now),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onHero.withValues(alpha: 0.72),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.prayer,
    required this.name,
    required this.time,
    required this.isNext,
  });

  final PrayerName prayer;
  final String name;
  final String time;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = isNext ? AppColors.primary : scheme.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: isNext ? AppColors.cardHighlightGradient : null,
        color: isNext ? null : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isNext
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.28),
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          AnimatedPrayerIcon(
            prayer: prayer,
            color: iconColor,
            size: 18,
            emphasized: isNext,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isNext ? scheme.primary : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
