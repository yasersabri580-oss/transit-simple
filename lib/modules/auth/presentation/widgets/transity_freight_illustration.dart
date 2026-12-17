import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Original, resolution-independent freight artwork for the Transity sign-in
/// screen. Drawn in Flutter so it needs no downloaded or third-party image.
class TransityFreightIllustration extends StatelessWidget {
  const TransityFreightIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1.75,
        child: CustomPaint(
          painter: _FreightPainter(
            ink: colors.onPrimary,
            accent: colors.tertiary,
          ),
        ),
      ),
    );
  }
}

class _FreightPainter extends CustomPainter {
  const _FreightPainter({required this.ink, required this.accent});

  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    // Keep the line weights and the trucks/warehouse proportions stable.
    final scale = math.min(w / 560, h / 320);
    canvas.save();
    canvas.translate((w - 560 * scale) / 2, (h - 320 * scale) / 2);
    canvas.scale(scale);

    final pale = Paint()..color = ink.withValues(alpha: 0.09);
    final outline = Paint()
      ..color = ink.withValues(alpha: 0.62)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(38, 38, 484, 244),
        const Radius.circular(28),
      ),
      pale,
    );

    // Two destination points joined by a dotted freight route.
    final route = Path()
      ..moveTo(112, 202)
      ..cubicTo(191, 72, 334, 291, 454, 109);
    final metrics = route.computeMetrics();
    for (final metric in metrics) {
      for (double d = 0; d < metric.length; d += 18) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent != null) {
          canvas.drawCircle(
            tangent.position,
            3.1,
            Paint()..color = ink.withValues(alpha: 0.31),
          );
        }
      }
    }

    _pin(canvas, const Offset(112, 202), ink);
    _pin(canvas, const Offset(454, 109), ink);

    // Warehouse building, loading door and roof.
    final building = RRect.fromRectAndRadius(
      const Rect.fromLTWH(280, 126, 145, 112),
      const Radius.circular(9),
    );
    canvas.drawRRect(building, Paint()..color = ink.withValues(alpha: 0.88));
    final roof = Path()
      ..moveTo(269, 128)
      ..lineTo(353, 80)
      ..lineTo(438, 128)
      ..close();
    canvas.drawPath(roof, Paint()..color = ink.withValues(alpha: 0.96));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(326, 166, 52, 72),
        const Radius.circular(5),
      ),
      Paint()..color = accent.withValues(alpha: 0.88),
    );
    canvas.drawLine(const Offset(352, 166), const Offset(352, 238), outline);
    canvas.drawLine(const Offset(326, 187), const Offset(378, 187), outline);
    canvas.drawLine(const Offset(326, 211), const Offset(378, 211), outline);

    // Truck silhouette in front of the distribution hub.
    final body = Paint()..color = ink.withValues(alpha: 0.96);
    final truck = RRect.fromRectAndRadius(
      const Rect.fromLTWH(111, 181, 162, 70),
      const Radius.circular(10),
    );
    canvas.drawRRect(truck, body);
    final cab = Path()
      ..moveTo(273, 201)
      ..lineTo(307, 201)
      ..quadraticBezierTo(318, 201, 324, 211)
      ..lineTo(339, 234)
      ..lineTo(339, 251)
      ..lineTo(273, 251)
      ..close();
    canvas.drawPath(cab, body);
    final glass = Path()
      ..moveTo(283, 209)
      ..lineTo(303, 209)
      ..lineTo(317, 229)
      ..lineTo(283, 229)
      ..close();
    canvas.drawPath(glass, Paint()..color = accent.withValues(alpha: 0.9));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(131, 196, 103, 30),
        const Radius.circular(4),
      ),
      Paint()..color = ink.withValues(alpha: 0.16),
    );
    for (final x in [149.0, 292.0]) {
      canvas.drawCircle(Offset(x, 253), 19, body);
      canvas.drawCircle(
        Offset(x, 253),
        9,
        Paint()..color = accent.withValues(alpha: 0.94),
      );
    }
    canvas.drawLine(const Offset(102, 275), const Offset(365, 275), outline);

    // Small stacked parcel marks connect the imagery to freight accounting.
    final cratePaint = Paint()..color = ink.withValues(alpha: 0.77);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(439, 208, 35, 35),
        const Radius.circular(4),
      ),
      cratePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(477, 208, 35, 35),
        const Radius.circular(4),
      ),
      cratePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(458, 171, 35, 34),
        const Radius.circular(4),
      ),
      cratePaint,
    );
    canvas.restore();
  }

  void _pin(Canvas canvas, Offset at, Color color) {
    canvas.drawCircle(
      at,
      18,
      Paint()..color = color.withValues(alpha: 0.19),
    );
    canvas.drawCircle(
      at,
      10,
      Paint()..color = color.withValues(alpha: 0.94),
    );
    canvas.drawCircle(
      at,
      4,
      Paint()..color = accent.withValues(alpha: 0.95),
    );
  }

  @override
  bool shouldRepaint(covariant _FreightPainter old) =>
      old.ink != ink || old.accent != accent;
}