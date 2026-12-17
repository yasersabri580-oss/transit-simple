import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Original, fully vector freight illustration for the sign-in hero.
/// Scales without image files, network access, or baked-in language.
class TransityLoginScene extends StatelessWidget {
  const TransityLoginScene({super.key, required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          painter: _TransityScenePainter(colorScheme),
          child: const SizedBox.expand(),
        ),
      );
}

class _TransityScenePainter extends CustomPainter {
  const _TransityScenePainter(this.colors);

  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    const illustrationSize = Size(660, 280);
    final scale = math.min(
      size.width / illustrationSize.width,
      size.height / illustrationSize.height,
    );
    canvas.save();
    canvas.translate(
      (size.width - illustrationSize.width * scale) / 2,
      size.height - illustrationSize.height * scale,
    );
    canvas.scale(scale);

    final blue = colors.primary;
    final distant = Color.lerp(colors.surface, blue, .22)!;
    final distant2 = Color.lerp(colors.surface, blue, .36)!;
    final road = Color.lerp(colors.surface, colors.onSurface, .14)!;
    final dark = Color.lerp(blue, colors.onSurface, .38)!;

    // Wispy sky and distant logistics-city skyline.
    for (final cloud in [
      const Rect.fromLTWH(68, 36, 92, 18),
      const Rect.fromLTWH(383, 36, 76, 16),
    ]) {
      canvas.drawOval(cloud, Paint()..color = colors.surface.withValues(alpha: .52));
    }
    for (final building in [
      const Rect.fromLTWH(55, 100, 35, 92),
      const Rect.fromLTWH(96, 126, 37, 68),
      const Rect.fromLTWH(144, 81, 42, 116),
      const Rect.fromLTWH(198, 111, 37, 92),
      const Rect.fromLTWH(443, 101, 45, 93),
      const Rect.fromLTWH(491, 63, 42, 135),
      const Rect.fromLTWH(549, 113, 42, 82),
      const Rect.fromLTWH(602, 129, 29, 76),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(building, const Radius.circular(3)),
        Paint()..color = distant,
      );
    }

    // Parallel overpass behind the truck.
    final bridge = Paint()..color = distant2.withValues(alpha: .76);
    canvas.drawRect(const Rect.fromLTWH(0, 181, 660, 10), bridge);
    canvas.drawRect(const Rect.fromLTWH(25, 191, 10, 44), bridge);
    canvas.drawRect(const Rect.fromLTWH(430, 191, 12, 44), bridge);
    canvas.drawRect(const Rect.fromLTWH(615, 191, 12, 44), bridge);

    // Road / lane markers. Keep the scene intentionally low-contrast.
    final highway = Path()
      ..moveTo(0, 238)
      ..lineTo(660, 219)
      ..lineTo(660, 280)
      ..lineTo(0, 280)
      ..close();
    canvas.drawPath(highway, Paint()..color = road);
    for (final x in [16.0, 176.0, 336.0, 496.0]) {
      final line = Path()
        ..moveTo(x, 265)
        ..lineTo(x + 95, 259);
      canvas.drawPath(
        line,
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..color = colors.surface.withValues(alpha: .85),
      );
    }

    // Freight container.
    const trailer = Rect.fromLTWH(165, 154, 255, 76);
    final trailerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(colors.surface, blue, .10)!, distant2],
      ).createShader(trailer);
    canvas.drawRRect(
      RRect.fromRectAndRadius(trailer, const Radius.circular(7)),
      trailerPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(trailer, const Radius.circular(7)),
      Paint()
        ..color = blue.withValues(alpha: .28)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Container rails and loading markings.
    for (var x = 180.0; x < 410; x += 22) {
      canvas.drawLine(
        Offset(x, 160),
        Offset(x, 223),
        Paint()
          ..color = blue.withValues(alpha: .14)
          ..strokeWidth = 1.2,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(255, 174, 77, 21),
        const Radius.circular(9),
      ),
      Paint()..color = blue.withValues(alpha: .78),
    );
    // Subtle stylized direction arrow on the vehicle.
    final arrow = Path()
      ..moveTo(277, 181)
      ..lineTo(305, 181)
      ..lineTo(295, 188)
      ..lineTo(305, 188)
      ..lineTo(297, 194)
      ..lineTo(284, 194)
      ..lineTo(291, 187)
      ..lineTo(275, 187)
      ..close();
    canvas.drawPath(arrow, Paint()..color = colors.onPrimary);

    // Cab sits on the physical left, never mirrored by text direction.
    final cabShape = Path()
      ..moveTo(115, 189)
      ..lineTo(131, 162)
      ..quadraticBezierTo(137, 154, 148, 154)
      ..lineTo(166, 154)
      ..lineTo(166, 231)
      ..lineTo(109, 231)
      ..lineTo(109, 205)
      ..close();
    canvas.drawPath(cabShape, Paint()..color = dark);
    final window = Path()
      ..moveTo(124, 190)
      ..lineTo(138, 164)
      ..lineTo(155, 164)
      ..lineTo(155, 192)
      ..close();
    canvas.drawPath(
      window,
      Paint()..color = Color.lerp(colors.surface, blue, .42)!,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(109, 212, 12, 7),
        const Radius.circular(2),
      ),
      Paint()..color = colors.tertiary.withValues(alpha: .88),
    );

    final undercarriage = Paint()..color = dark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(114, 226, 310, 12),
        const Radius.circular(5),
      ),
      undercarriage,
    );
    for (final wheelX in [148.0, 338.0, 389.0]) {
      canvas.drawCircle(Offset(wheelX, 239), 18, undercarriage);
      canvas.drawCircle(
        Offset(wheelX, 239),
        9,
        Paint()..color = colors.surfaceContainerHigh,
      );
      canvas.drawCircle(
        Offset(wheelX, 239),
        4,
        Paint()..color = distant2,
      );
    }

    // Destination marker + gentle dotted arc - distinct from live tracking.
    final dots = Paint()..color = blue.withValues(alpha: .44);
    for (var i = 0; i <= 12; i++) {
      final t = i / 12.0;
      final x = 450 + 125 * t;
      final y = 159 - 60 * math.sin(t * math.pi);
      canvas.drawCircle(Offset(x, y), 2.2, dots);
    }
    canvas.drawCircle(
      const Offset(579, 156),
      15,
      Paint()..color = blue.withValues(alpha: .10),
    );
    canvas.drawCircle(
      const Offset(579, 156),
      9,
      Paint()..color = blue.withValues(alpha: .84),
    );
    canvas.drawCircle(
      const Offset(579, 156),
      3.2,
      Paint()..color = colors.onPrimary,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TransityScenePainter oldDelegate) =>
      oldDelegate.colors != colors;
}
