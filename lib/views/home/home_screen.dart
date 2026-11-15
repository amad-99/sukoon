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
import '../widgets/prayer_countdown_progress.dart';
import '../widgets/prayer_name_l10n.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayer = context.watch<PrayerProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 252,
            pinned: true,
            centerTitle: true,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onHero,
            // Collapsed bar only — expanded name is under the moving pray icon.
            title: Text(
              l10n.appName,
              style: TextStyle(
                color: AppColors.onHero,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroBackground(
                child: prayer.next == null
                    ? const SizedBox.shrink()
                    : _CountdownCard(next: prayer.next!, l10n: l10n),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _LocationStatusBanner(
              prayer: prayer,
              cityName: context.watch<SettingsProvider>().settings.cityName,
              cityId: context.watch<SettingsProvider>().settings.cityId,
              l10n: l10n,
            ),
          ),
          if (prayer.loading && prayer.today == null)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (prayer.error != null && prayer.today == null)
            SliverFillRemaining(
              child: Center(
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
              ),
            )
          else if (prayer.today != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        l10n.prayerTimes,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    );
                  }
                  final entry = prayer.today!.asList[index - 1];
                  final isNext =
                      prayer.next?.name == entry.key &&
                      prayer.next!.time.day == entry.value.day;
                  return _PrayerTile(
                    prayer: entry.key,
                    name: entry.key.label(l10n),
                    time: formatPrayerClock(context, entry.value),
                    isNext: isNext,
                  );
                }, childCount: 1 + prayer.today!.asList.length),
              ),
            ),
        ],
      ),
    );
  }
}

class _LocationStatusBanner extends StatelessWidget {
  const _LocationStatusBanner({
    required this.prayer,
    required this.cityName,
    required this.cityId,
    required this.l10n,
  });

  final PrayerProvider prayer;
  final String cityName;
  final String cityId;
  final AppLocalizations l10n;

  String _message() {
    if (prayer.usedFallback) {
      switch (prayer.locationFailure) {
        case LocationFailure.serviceDisabled:
          return l10n.locationServiceDisabled;
        case LocationFailure.permissionDenied:
          return l10n.locationPermissionDenied;
        case LocationFailure.permissionDeniedForever:
          return l10n.locationPermissionDeniedForever;
        case LocationFailure.timeout:
          return l10n.locationTimeout;
        case LocationFailure.unavailable:
          return l10n.locationUnavailable;
        case LocationFailure.none:
          return l10n.usingDefaultLocation;
      }
    }

    final loc = prayer.location;
    if (loc == null) return l10n.loading;
    if (loc.isGps) {
      return l10n.usingGpsLocation(loc.displayName);
    }
    return l10n.usingCityLocation(
      selectedCityLabel(l10n, cityName: cityName, cityId: cityId),
    );
  }

  Future<void> _onAction(BuildContext context) async {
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
    final needsSettings =
        prayer.locationFailure == LocationFailure.serviceDisabled ||
        prayer.locationFailure == LocationFailure.permissionDeniedForever;
    final actionLabel = needsSettings ? l10n.enableLocation : l10n.syncLocation;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: warn ? null : AppColors.cardHighlightGradient,
        color: warn ? AppColors.secondary : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            warn ? Icons.location_off_outlined : Icons.my_location,
            size: 20,
            color: AppColors.ink,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _message(),
              style: TextStyle(fontSize: 13, color: AppColors.ink),
            ),
          ),
          if (prayer.loading)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            TextButton(
              onPressed: () => _onAction(context),
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }
}

class _HeroBackground extends StatelessWidget {
  const _HeroBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            child: child,
          ),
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

class _CountdownCardState extends State<_CountdownCard> {
  Timer? _tick;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _computeRemaining();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _computeRemaining());
    });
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.nextPrayer}: ${widget.next.name.label(l10n)}',
          style: TextStyle(
            color: AppColors.onHero.withValues(alpha: 0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}',
          style: TextStyle(
            color: AppColors.heroCountdown,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            height: 1.05,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          l10n.countdown,
          style: TextStyle(
            color: AppColors.onHero.withValues(alpha: 0.65),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        PrayerCountdownProgress(
          progress: _liveProgress(),
          labelUnderIcon: l10n.appName,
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
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: isNext ? AppColors.cardHighlightGradient : null,
        color: isNext ? null : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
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
            emphasized: isNext,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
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
