import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/prayer_provider.dart';
import '../../services/qibla_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  final QiblaService _qiblaService = QiblaService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = context.watch<PrayerProvider>().location;
    final lat = location?.latitude ?? AppConstants.defaultLatitude;
    final lng = location?.longitude ?? AppConstants.defaultLongitude;
    final qiblaBearing =
        _qiblaService.bearingToKaaba(latitude: lat, longitude: lng);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.qiblaDirection),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: StreamBuilder<CompassEvent?>(
        stream: FlutterCompass.events,
        builder: (context, snapshot) {
          if (snapshot.hasError ||
              (snapshot.connectionState == ConnectionState.active &&
                  snapshot.data?.heading == null &&
                  !snapshot.hasData)) {
            return _Message(text: l10n.compassUnavailable);
          }

          if (!snapshot.hasData || snapshot.data?.heading == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.loading),
                ],
              ),
            );
          }

          final heading = snapshot.data!.heading!;
          final offset = _qiblaService.qiblaOffset(
            deviceHeading: heading,
            qiblaBearing: qiblaBearing,
          );
          final aligned = offset.abs() < 8;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: _InfoBanner(
                  title: l10n.pointToKaaba,
                  bearingLabel:
                      '${l10n.bearing}: ${l10n.degrees(qiblaBearing.toStringAsFixed(1))}',
                ),
              ),
              // Compass locked to the visual center of remaining space.
              Expanded(
                child: Center(
                  child: _CompassDial(
                    headingRadians: heading * math.pi / 180,
                    qiblaOffsetRadians: offset * math.pi / 180,
                    aligned: aligned,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: _StatusCard(
                  degreesOff: offset.abs(),
                  aligned: aligned,
                  l10n: l10n,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.title, required this.bearingLabel});

  final String title;
  final String bearingLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: AppColors.cardHighlightGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            bearingLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.degreesOff,
    required this.aligned,
    required this.l10n,
  });

  final double degreesOff;
  final bool aligned;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: aligned
            ? AppColors.primary.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: aligned
              ? AppColors.primary
              : AppColors.secondary.withValues(alpha: 0.7),
          width: aligned ? 1.6 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.degrees(degreesOff.toStringAsFixed(0)),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
          const SizedBox(height: 4),
          if (aligned)
            Text(
              l10n.pointToKaaba,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
        ],
      ),
    );
  }
}

class _CompassDial extends StatelessWidget {
  const _CompassDial({
    required this.headingRadians,
    required this.qiblaOffsetRadians,
    required this.aligned,
  });

  final double headingRadians;
  final double qiblaOffsetRadians;
  final bool aligned;

  static const double _size = 300;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final needle = aligned ? AppColors.primary : AppColors.deep;

    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft outer glow / plate
          Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white,
                  AppColors.secondary.withValues(alpha: 0.55),
                  AppColors.surface,
                ],
                stops: const [0.45, 0.82, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.18),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          // Geographic dial (rotates opposite to device heading).
          Transform.rotate(
            angle: -headingRadians,
            child: CustomPaint(
              size: const Size(_size, _size),
              painter: _DialPainter(
                ringColor: primary,
                accentColor: AppColors.secondary,
              ),
            ),
          ),
          // Qibla needle — tip points toward Kaaba.
          Transform.rotate(
            angle: qiblaOffsetRadians,
            child: SizedBox(
              width: _size,
              height: _size,
              child: Align(
                alignment: const Alignment(0, -0.42),
                child: Icon(
                  Icons.navigation_rounded,
                  size: 64,
                  color: needle,
                  shadows: [
                    Shadow(
                      color: needle.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Kaaba marker under tip when roughly aligned
          if (aligned)
            Positioned(
              top: 48,
              child: Icon(
                Icons.mosque_rounded,
                size: 22,
                color: primary.withValues(alpha: 0.9),
              ),
            ),
          // Center hub
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.35),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({required this.ringColor, required this.accentColor});

  final Color ringColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer ring
    final outer = Paint()
      ..color = ringColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius - 10, outer);

    // Inner ring
    final inner = Paint()
      ..color = accentColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 36, inner);

    final tick = Paint()
      ..color = ringColor
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180;
      final isCardinal = i % 18 == 0;
      final isMajor = i % 6 == 0;
      final outerR = radius - 14;
      final innerR = isCardinal
          ? radius - 42
          : isMajor
              ? radius - 30
              : radius - 22;
      tick.strokeWidth = isCardinal ? 3.5 : (isMajor ? 2 : 1);
      tick.color = isCardinal
          ? ringColor
          : ringColor.withValues(alpha: isMajor ? 0.75 : 0.4);
      canvas.drawLine(
        Offset(
          center.dx + outerR * math.sin(angle),
          center.dy - outerR * math.cos(angle),
        ),
        Offset(
          center.dx + innerR * math.sin(angle),
          center.dy - innerR * math.cos(angle),
        ),
        tick,
      );
    }

    _paintLabel(canvas, center, radius, 0, 'N', ringColor);
    _paintLabel(canvas, center, radius, 90, 'E', ringColor.withValues(alpha: 0.75));
    _paintLabel(canvas, center, radius, 180, 'S', ringColor.withValues(alpha: 0.75));
    _paintLabel(canvas, center, radius, 270, 'W', ringColor.withValues(alpha: 0.75));
  }

  void _paintLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double degrees,
    String text,
    Color color,
  ) {
    final angle = degrees * math.pi / 180;
    final r = radius - 58;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: text == 'N' ? 20 : 16,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        center.dx + r * math.sin(angle) - tp.width / 2,
        center.dy - r * math.cos(angle) - tp.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor ||
      oldDelegate.accentColor != accentColor;
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}
