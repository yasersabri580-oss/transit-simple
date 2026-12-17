import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design_config.dart';

/// Effective styling for Flutter component families. The Material subthemes
/// and the shared widgets reference the same role definitions.
class AppDesignTheme extends ThemeExtension<AppDesignTheme> {
  const AppDesignTheme(this.config);

  final DesignConfig config;

  static AppDesignTheme of(BuildContext context) =>
      Theme.of(context).extension<AppDesignTheme>() ??
      const AppDesignTheme(DesignConfig.approved);

  BorderRadius get controlRadius => BorderRadius.circular(config.controlRadius);

  EdgeInsets get surfacePadding => EdgeInsets.all(config.surfacePadding);

  double fieldSpacing(double baseline) => baseline * config.fieldGap / 16;

  double get cardSpacing => config.cardGap;

  double get sectionSpacing => config.sectionGap;

  double get actionIconSize => config.iconSize - 3;

  double get navigationHeight =>
      config.navigation == DesignNavigation.compact ? 68 : 76;

  Duration motion(BuildContext context, int milliseconds) =>
      MediaQuery.disableAnimationsOf(context) ||
          config.motion == DesignMotion.still
      ? Duration.zero
      : Duration(
          milliseconds: config.motion == DesignMotion.gentle
              ? (milliseconds * .65).round()
              : milliseconds,
        );

  Curve get motionCurve =>
      config.motion == DesignMotion.gentle ? Curves.easeOutCubic : Curves.ease;

  ColorScheme surfaces(ColorScheme base) {
    final dark = base.brightness == Brightness.dark;
    final tint = switch (config.surface) {
      DesignSurface.approved => null,
      DesignSurface.cool =>
        dark ? const Color(0xff253e66) : const Color(0xffdbeaff),
      DesignSurface.warm =>
        dark ? const Color(0xff473728) : const Color(0xfff8ead5),
      DesignSurface.neutral =>
        dark ? const Color(0xff35363a) : const Color(0xffe7e7e8),
    };
    if (tint == null) return base;
    Color blend(Color color, double factor) =>
        Color.lerp(color, tint, config.surfaceTint * factor)!;
    return base.copyWith(
      surface: blend(base.surface, .60),
      surfaceDim: blend(base.surfaceDim, .50),
      surfaceBright: blend(base.surfaceBright, .38),
      surfaceContainerLowest: blend(base.surfaceContainerLowest, .34),
      surfaceContainerLow: blend(base.surfaceContainerLow, .40),
      surfaceContainer: blend(base.surfaceContainer, .45),
      surfaceContainerHigh: blend(base.surfaceContainerHigh, .48),
      surfaceContainerHighest: blend(base.surfaceContainerHighest, .50),
    );
  }

  Color cardColor(ColorScheme scheme) => scheme.brightness == Brightness.dark
      ? scheme.surfaceContainerLow
      : scheme.surfaceContainerLowest;

  Color panelColor(ColorScheme scheme) => config.border == DesignBorder.none
      ? scheme.surfaceContainer
      : scheme.surfaceContainerLow;

  BorderSide _cardBorder(ColorScheme scheme) => switch (config.border) {
    DesignBorder.none => BorderSide.none,
    DesignBorder.quiet => BorderSide(
      color: scheme.outlineVariant.withValues(alpha: config.borderContrast),
      width: config.borderWidth,
    ),
    DesignBorder.defined => BorderSide(
      color: Color.lerp(
        scheme.outlineVariant,
        scheme.outline,
        config.borderContrast,
      )!,
      width: config.borderWidth,
    ),
  };

  RoundedRectangleBorder cardShape(
    ColorScheme scheme, {
    bool selected = false,
  }) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(config.cardRadius),
    side: selected
        ? BorderSide(
            color: scheme.primary,
            width: math.max(1.5, config.borderWidth),
          )
        : _cardBorder(scheme),
  );

  RoundedRectangleBorder panelShape(ColorScheme scheme) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(config.cardRadius),
        side: config.border == DesignBorder.quiet
            ? BorderSide(
                color: scheme.outlineVariant,
                width: config.borderWidth,
              )
            : _cardBorder(scheme),
      );

  CardThemeData cards(ColorScheme scheme) => CardThemeData(
    color: cardColor(scheme),
    elevation: config.elevation,
    shadowColor: scheme.shadow.withAlpha(
      (config.shadowIntensity * 255).round(),
    ),
    surfaceTintColor: Colors.transparent,
    shape: cardShape(scheme),
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
  );

  double get desktopDialogElevation => 15 + config.elevation;

  Color desktopDialogShadow(ColorScheme scheme) =>
      scheme.shadow.withValues(alpha: .12 + config.shadowIntensity);

  BorderRadius get desktopDialogRadius =>
      BorderRadius.circular(config.dialogRadius - 8);

  RoundedRectangleBorder dialogShape({bool sheet = false}) =>
      RoundedRectangleBorder(
        borderRadius: sheet
            ? BorderRadius.vertical(top: Radius.circular(config.dialogRadius))
            : BorderRadius.circular(config.dialogRadius),
      );

  static double contrast(Color first, Color second) {
    final a = first.computeLuminance();
    final b = second.computeLuminance();
    return (math.max(a, b) + .05) / (math.min(a, b) + .05);
  }

  @override
  AppDesignTheme copyWith({DesignConfig? config}) =>
      AppDesignTheme(config ?? this.config);

  @override
  AppDesignTheme lerp(covariant AppDesignTheme? other, double t) =>
      other != null && t >= .5 ? other : this;
}
