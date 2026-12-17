import 'package:flutter/material.dart';

export '../../theme_builder/theme/app_design_theme.dart';
export '../../theme_builder/theme/design_config.dart';

/// Small, stable layout tokens shared by Barchelani widgets.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 24;
}

abstract final class AppTouchTarget {
  static const double minimum = 44;
  static const double preferred = 48;
}

extension AppColorOpacity on Color {
  Color appOpacity(double opacity) => withAlpha((opacity * 255).round());
}
