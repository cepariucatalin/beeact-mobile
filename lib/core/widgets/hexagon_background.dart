import 'dart:math' as math;

import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:flutter/material.dart';

class HexagonBackground extends StatelessWidget {
  const HexagonBackground({
    super.key,
    this.height = 260,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _HexagonBackgroundPainter(),
        ),
      ),
    );
  }
}

class _HexagonBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          BrandTheme.cyan.withValues(alpha: 0.18),
          BrandTheme.mint.withValues(alpha: 0.1),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.72, size.height * 0.22),
          radius: size.width * 0.42,
        ),
      );

    canvas.drawRect(Offset.zero & size, glowPaint);

    const radius = 22.0;
    const hexWidth = 38.1051177665;
    const hexHeight = radius * 2;
    const verticalStep = hexHeight * 0.76;
    final columns = (size.width / hexWidth).ceil() + 2;
    final rows = (size.height / verticalStep).ceil() + 2;

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < columns; col++) {
        final x = col * hexWidth + (row.isOdd ? hexWidth / 2 : 0);
        final y = row * verticalStep;
        final center = Offset(x, y);
        final distanceFactor = (1 - (y / size.height)).clamp(0.0, 1.0);
        final strokeColor = Color.lerp(
          BrandTheme.cyan.withValues(alpha: 0.06),
          BrandTheme.lime.withValues(alpha: 0.22),
          distanceFactor,
        )!;

        final path = _hexagonPath(center, radius);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = strokeColor,
        );

        if ((row + col) % 4 == 0) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.fill
              ..color = BrandTheme.cyan.withValues(alpha: 0.025 * distanceFactor),
          );
        }
      }
    }
  }

  Path _hexagonPath(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3 * i) - (math.pi / 6);
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
