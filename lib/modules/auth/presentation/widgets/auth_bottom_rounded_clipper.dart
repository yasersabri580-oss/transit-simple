import 'package:flutter/material.dart';

/// A [CustomClipper] that clips the **bottom** edge of the widget into a
/// smooth outward curve (convex), giving the blue auth-header its
/// characteristic rounded-bottom shape.
class AuthBottomRoundedClipper extends CustomClipper<Path> {
  const AuthBottomRoundedClipper({this.curveHeight = 40});

  /// How many logical pixels the curve bows below the straight baseline.
  final double curveHeight;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - curveHeight)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + curveHeight,
        size.width,
        size.height - curveHeight,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(AuthBottomRoundedClipper old) =>
      old.curveHeight != curveHeight;
}
