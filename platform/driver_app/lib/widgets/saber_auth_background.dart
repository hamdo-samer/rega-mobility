import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../brand_colors.dart';

class SaberAuthBackground extends StatelessWidget {
  final Widget child;
  final bool denseHeader;

  const SaberAuthBackground({
    super.key,
    required this.child,
    this.denseHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: _SaberBackdrop()),
          Positioned(
            top: denseHeader ? -110 : -80,
            right: -90,
            child: SizedBox(
              width: denseHeader ? 280 : 340,
              height: denseHeader ? 280 : 340,
              child: CustomPaint(painter: _GlobePainter()),
            ),
          ),
          Positioned(
            top: denseHeader ? 0 : 24,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: denseHeader ? 120 : 190,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      SaberPalette.goldAccent.withValues(alpha: 0.35),
                      SaberPalette.blackBackground.withValues(alpha: 0.12),
                      Colors.black.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class SaberLogoMark extends StatelessWidget {
  final String asset;
  final double size;

  const SaberLogoMark({super.key, required this.asset, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.78),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: SaberPalette.goldAccent.withValues(alpha: 0.22),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(child: Image.asset(asset, fit: BoxFit.cover)),
    );
  }
}

class _SaberBackdrop extends StatelessWidget {
  const _SaberBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF090909),
            SaberPalette.cardGrey,
            Color(0xFF1C1608),
            Color(0xFF120F08),
          ],
          stops: [0, 0.42, 0.72, 1],
        ),
      ),
      child: CustomPaint(
        painter: _GoldSweepPainter(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.bottomCenter,
              radius: 1.05,
              colors: [
                SaberPalette.goldAccent.withValues(alpha: 0.20),
                SaberPalette.cardGrey.withValues(alpha: 0.62),
                Colors.transparent,
              ],
              stops: const [0, 0.46, 1],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldSweepPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          SaberPalette.goldAccent.withValues(alpha: 0),
          SaberPalette.goldAccent.withValues(alpha: 0.16),
          SaberPalette.goldAccent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(-size.width * 0.15, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.08,
        size.width * 1.15,
        size.height * 0.36,
      )
      ..lineTo(size.width * 1.15, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.20,
        -size.width * 0.15,
        size.height * 0.42,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlobePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = SaberPalette.goldAccent.withValues(alpha: 0.22);

    canvas.drawCircle(center, radius, paint);

    for (final factor in const [0.32, 0.58, 0.82]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2 * factor,
          height: radius * 2,
        ),
        paint,
      );
    }

    for (final factor in const [-0.48, -0.2, 0.2, 0.48]) {
      final y = center.dy + radius * factor;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx, y),
          width: radius * 1.85,
          height: radius * 0.42,
        ),
        math.pi,
        math.pi,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
