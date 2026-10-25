import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/prayer_times_model.dart';

/// Soft looping animation for each prayer / solar marker icon.
class AnimatedPrayerIcon extends StatefulWidget {
  const AnimatedPrayerIcon({
    super.key,
    required this.prayer,
    required this.color,
    this.size = 26,
    this.emphasized = false,
  });

  final PrayerName prayer;
  final Color color;
  final double size;
  final bool emphasized;

  @override
  State<AnimatedPrayerIcon> createState() => _AnimatedPrayerIconState();
}

class _AnimatedPrayerIconState extends State<AnimatedPrayerIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final ms = widget.emphasized ? 1800 : 2600;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ms),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant AnimatedPrayerIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emphasized != widget.emphasized) {
      _controller.duration =
          Duration(milliseconds: widget.emphasized ? 1800 : 2600);
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData get _icon {
    switch (widget.prayer) {
      case PrayerName.fajr:
        return Icons.nights_stay_rounded;
      case PrayerName.sunrise:
        return Icons.wb_twilight_rounded;
      case PrayerName.dhuhr:
        return Icons.wb_sunny_rounded;
      case PrayerName.asr:
        return Icons.wb_cloudy_rounded;
      case PrayerName.maghrib:
        return Icons.nightlight_round;
      case PrayerName.isha:
        return Icons.dark_mode_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final amp = widget.emphasized ? 1.0 : 0.65;

    return SizedBox(
      width: widget.size + 6,
      height: widget.size + 6,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          final wobble = (t - 0.5) * 2; // -1..1

          final icon = switch (widget.prayer) {
            PrayerName.fajr || PrayerName.isha => Transform.translate(
                offset: Offset(0, -2.2 * wobble * amp),
                child: Transform.rotate(
                  angle: 0.08 * wobble * amp,
                  child: child,
                ),
              ),
            PrayerName.sunrise => Transform.translate(
                offset: Offset(0, 3 * (1 - t) * amp),
                child: Opacity(
                  opacity: (0.72 + 0.28 * t).clamp(0.0, 1.0),
                  child: child,
                ),
              ),
            PrayerName.dhuhr => Transform.rotate(
                angle: t * math.pi * 0.35 * amp,
                child: Transform.scale(
                  scale: 1 + 0.08 * math.sin(t * math.pi) * amp,
                  child: child,
                ),
              ),
            PrayerName.asr => Transform.translate(
                offset: Offset(2.5 * wobble * amp, -1.2 * wobble * amp),
                child: child,
              ),
            PrayerName.maghrib => Transform.translate(
                offset: Offset(0, -2.5 * wobble * amp),
                child: Transform.scale(
                  scale: 1 + 0.06 * math.sin(t * math.pi) * amp,
                  child: child,
                ),
              ),
          };

          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.emphasized)
                Container(
                  width: widget.size + 4,
                  height: widget.size + 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(
                      alpha: 0.12 + 0.14 * t,
                    ),
                  ),
                ),
              icon,
            ],
          );
        },
        child: Icon(_icon, size: widget.size, color: widget.color),
      ),
    );
  }
}
