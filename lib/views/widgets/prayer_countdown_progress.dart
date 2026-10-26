import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Progress line from previous prayer → next adhan, with an animated
/// praying figure riding the leading edge of the fill.
class PrayerCountdownProgress extends StatelessWidget {
  const PrayerCountdownProgress({
    super.key,
    required this.progress,
    this.labelUnderIcon,
  });

  final double progress;

  /// Centered directly under the moving pray icon (follows its position).
  final String? labelUnderIcon;

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final edgeX = isRtl ? (1.0 - 2.0 * p) : (-1.0 + 2.0 * p);
    final hasLabel = labelUnderIcon != null && labelUnderIcon!.isNotEmpty;

    return SizedBox(
      height: hasLabel ? 64 : 36,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Track — vertically centered in the upper band (icon zone).
              Positioned(
                top: 14,
                left: 0,
                right: 0,
                child: Container(
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.onHero.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              // Fill
              Positioned(
                top: 14,
                left: isRtl ? null : 0,
                right: isRtl ? 0 : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  height: 7,
                  width: constraints.maxWidth * p,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.heroCountdown.withValues(alpha: 0.55),
                        AppColors.heroCountdown,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.heroCountdown.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              // Icon + optional label, locked to the tip of the fill.
              Align(
                alignment: Alignment(edgeX, -1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _AnimatedPrayIcon(),
                    if (hasLabel) ...[
                      const SizedBox(height: 8),
                      Text(
                        labelUnderIcon!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.onHero.withValues(alpha: 0.95),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AnimatedPrayIcon extends StatefulWidget {
  const _AnimatedPrayIcon();

  @override
  State<_AnimatedPrayIcon> createState() => _AnimatedPrayIconState();
}

class _AnimatedPrayIconState extends State<_AnimatedPrayIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bob;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _bob = Tween<double>(begin: -2.5, end: 2.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _glow = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _bob.value),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.onHero.withValues(alpha: 0.95),
              boxShadow: [
                BoxShadow(
                  color: AppColors.heroCountdown.withValues(alpha: _glow.value),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: CustomPaint(
        painter: _PraySilhouettePainter(color: AppColors.primary),
      ),
    );
  }
}

/// Simple praying silhouette (bowed figure).
class _PraySilhouettePainter extends CustomPainter {
  _PraySilhouettePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2 + 1;

    // Head
    canvas.drawCircle(Offset(cx - 1, cy - 7.5), 3.2, paint);

    // Bowed torso / arms (arc)
    final body = Path()
      ..moveTo(cx - 5, cy - 3)
      ..quadraticBezierTo(cx - 8, cy + 2, cx - 2, cy + 7)
      ..quadraticBezierTo(cx + 6, cy + 5, cx + 7, cy - 1)
      ..quadraticBezierTo(cx + 4, cy - 4, cx - 1, cy - 3.5)
      ..close();
    canvas.drawPath(body, paint);

    // Soft prayer mat line
    final mat = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - 9, cy + 9),
      Offset(cx + 9, cy + 9),
      mat,
    );

    // Tiny sparkle (presence)
    final sparkle = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx + 8, cy - 8), 1.2, sparkle);
    canvas.drawCircle(
      Offset(cx + 8 + 1.5 * math.cos(0.4), cy - 8 - 1.5 * math.sin(0.4)),
      0.6,
      sparkle,
    );
  }

  @override
  bool shouldRepaint(covariant _PraySilhouettePainter oldDelegate) =>
      oldDelegate.color != color;
}
