// Material defaults and the approved Transity design configuration.

import 'package:flutter/material.dart';
import '../palettes/app_colors.dart';
import 'app_design_theme.dart';
import 'design_config.dart';

// ─── Shared radius tokens ────────────────────────────────────────────────────
const double _rXS = 6.0;
const double _rS = 10.0;
const double _rM = 12.0;
const double _rL = 16.0;
const double _rXL = 20.0;
const double _r2XL = 28.0;

// ─── Shared text themes ───────────────────────────────────────────────────────
const TextTheme _kTextTheme = TextTheme(
  displayLarge: TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.5,
    height: 1.12,
    fontFamily: "Vazir",
  ),
  displayMedium: TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3,
    height: 1.15,
    fontFamily: "Vazir",
  ),
  displaySmall: TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.2,
    height: 1.22,
    fontFamily: "Vazir",
  ),
  headlineLarge: TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.25,
    fontFamily: "Vazir",
  ),
  headlineMedium: TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.28,
    fontFamily: "Vazir",
  ),
  headlineSmall: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    height: 1.33,
    fontFamily: "Vazir",
  ),
  titleLarge: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    height: 1.27,
    fontFamily: "Vazir",
  ),
  titleMedium: TextStyle(
    fontFamily: "Vazir",
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.0,
    height: 1.50,
  ),
  titleSmall: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.0,
    height: 1.43,
    fontFamily: "Vazir",
  ),
  bodyLarge: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.55,
    fontFamily: "Vazir",
  ),
  bodyMedium: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.50,
    fontFamily: "Vazir",
  ),
  bodySmall: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.40,
    fontFamily: "Vazir",
  ),
  labelLarge: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
    fontFamily: "Vazir",
  ),
  labelMedium: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.33,
    fontFamily: "Vazir",
  ),
  labelSmall: TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
    height: 1.45,
    fontFamily: "Vazir",
  ),
);

// ═════════════════════════════════════════════════════════════════════════════
// LIGHT THEME
// ═════════════════════════════════════════════════════════════════════════════

ThemeData buildLightTheme([DesignConfig config = DesignConfig.approved]) {
  final design = AppDesignTheme(config);
  const palette = ColorScheme(
    brightness: Brightness.light,
    primary: LightColors.primary,
    onPrimary: LightColors.onPrimary,
    primaryContainer: LightColors.primaryContainer,
    onPrimaryContainer: LightColors.onPrimaryContainer,
    secondary: LightColors.secondary,
    onSecondary: LightColors.onSecondary,
    secondaryContainer: LightColors.secondaryContainer,
    onSecondaryContainer: LightColors.onSecondaryContainer,
    tertiary: LightColors.tertiary,
    onTertiary: LightColors.onTertiary,
    tertiaryContainer: LightColors.tertiaryContainer,
    onTertiaryContainer: LightColors.onTertiaryContainer,
    error: LightColors.error,
    onError: LightColors.onError,
    errorContainer: LightColors.errorContainer,
    onErrorContainer: LightColors.onErrorContainer,
    surface: LightColors.surface,
    onSurface: LightColors.onSurface,
    surfaceDim: LightColors.surfaceDim,
    surfaceBright: LightColors.surfaceBright,
    surfaceContainerLowest: LightColors.surfaceContainerLowest,
    surfaceContainerLow: LightColors.surfaceContainerLow,
    surfaceContainer: LightColors.surfaceContainer,
    surfaceContainerHigh: LightColors.surfaceContainerHigh,
    surfaceContainerHighest: LightColors.surfaceContainerHighest,
    onSurfaceVariant: LightColors.onSurfaceVariant,
    outline: LightColors.outline,
    outlineVariant: LightColors.outlineVariant,
    shadow: LightColors.shadow,
    scrim: LightColors.scrim,
    inverseSurface: LightColors.inverseSurface,
    onInverseSurface: LightColors.onInverseSurface,
    inversePrimary: LightColors.inversePrimary,
    primaryFixed: LightColors.primaryFixed,
    onPrimaryFixed: LightColors.onPrimaryFixed,
    secondaryFixed: LightColors.secondaryFixed,
    onSecondaryFixed: LightColors.onSecondaryFixed,
  );
  final cs = design.surfaces(palette);

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    fontFamily: "Vazir",
    textTheme: _kTextTheme,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,

    // ── Scaffold ─────────────────────────────────────────────────────────────
    scaffoldBackgroundColor: cs.surface,

    // ── Legacy / global top-level colors ────────────────────────────────────
    // Kept in sync so any widget still reading these (instead of colorScheme)
    // resolves to the same brand tokens.
    primaryColor: LightColors.primary,
    primaryColorLight: LightColors.primaryContainer,
    primaryColorDark: LightColors.onPrimaryContainer,
    canvasColor: cs.surface,
    dividerColor: LightColors.outlineVariant,
    disabledColor: LightColors.onSurfaceVariant.withValues(alpha: .38), // onSurfaceVariant @ 38 %
    focusColor: LightColors.primary.withValues(alpha: .12), // primary @ 12 %
    hoverColor: LightColors.onSurface.withValues(alpha: .04), // onSurface @ 4 %
    highlightColor: LightColors.primary.withValues(alpha: .08), // primary @ 8 %
    splashColor: LightColors.primary.withValues(alpha: .12), // primary @ 12 %
    hintColor: LightColors.onSurfaceVariant,
    indicatorColor: LightColors.primary,
    secondaryHeaderColor: LightColors.primaryContainer,
    unselectedWidgetColor: LightColors.onSurfaceVariant,
    shadowColor: LightColors.shadow,
    splashFactory: InkRipple.splashFactory,
    applyElevationOverlayColor: false,

    // ── Global Icon Theme ────────────────────────────────────────────────────
    iconTheme: const IconThemeData(
      color: LightColors.onSurfaceVariant,
      size: 22,
    ),
    primaryIconTheme: const IconThemeData(
      color: LightColors.onPrimary,
      size: 22,
    ),

    // ── AppBar ───────────────────────────────────────────────────────────────
    appBarTheme: const AppBarTheme(
      backgroundColor: LightColors.surface,
      foregroundColor: LightColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Color(0x14000000), // 8 % black
      surfaceTintColor: LightColors.primary,
      titleTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: LightColors.onSurfaceVariant, size: 22),
      actionsIconTheme: IconThemeData(
        color: LightColors.onSurfaceVariant,
        size: 22,
      ),
      centerTitle: false,
    ),

    // ── Elevated Button ──────────────────────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LightColors.primary,
        foregroundColor: LightColors.onPrimary,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── Filled Button ────────────────────────────────────────────────────────
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: LightColors.primary,
        foregroundColor: LightColors.onPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── Outlined Button ──────────────────────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LightColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: const BorderSide(color: LightColors.outlineVariant, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── Text Button ──────────────────────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: LightColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── FAB ──────────────────────────────────────────────────────────────────
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: LightColors.primary,
      foregroundColor: LightColors.onPrimary,
      elevation: 2,
      focusElevation: 4,
      hoverElevation: 4,
      highlightElevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rL)),
      ),
      extendedTextStyle: const TextStyle(
        fontFamily: "Vazir",
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    ),

    // ── Icon Button ──────────────────────────────────────────────────────────
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: LightColors.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
      ),
    ),

    // ── Input Decoration ─────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LightColors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: const BorderSide(color: LightColors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: const BorderSide(
          color: LightColors.outlineVariant,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: const BorderSide(color: LightColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: const BorderSide(color: LightColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: const BorderSide(color: LightColors.error, width: 2),
      ),
      hintStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 15,
      ),
      labelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 15,
      ),
      floatingLabelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.primary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      helperStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 12,
      ),
      errorStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.error,
        fontSize: 12,
      ),
    ),

    // ── Navigation Bar ───────────────────────────────────────────────────────
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      indicatorColor: LightColors.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 76,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: LightColors.primary, size: 22);
        }
        return const IconThemeData(
          color: LightColors.onSurfaceVariant,
          size: 22,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: "Vazir",
            color: LightColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(
          fontFamily: "Vazir",
          color: LightColors.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        );
      }),
    ),

    // ── Navigation Rail ──────────────────────────────────────────────────────
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      indicatorColor: LightColors.primaryContainer,
      elevation: 0,
      minWidth: 72,
      minExtendedWidth: 200,
      labelType: NavigationRailLabelType.all,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      selectedIconTheme: const IconThemeData(
        color: LightColors.primary,
        size: 22,
      ),
      unselectedIconTheme: const IconThemeData(
        color: LightColors.onSurfaceVariant,
        size: 22,
      ),
      selectedLabelTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.primary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),

    // ── Tab Bar ──────────────────────────────────────────────────────────────
    tabBarTheme: const TabBarThemeData(
      indicatorColor: LightColors.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: LightColors.primary,
      unselectedLabelColor: LightColors.onSurfaceVariant,
      labelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      dividerColor: LightColors.outlineVariant,
    ),

    // ── Bottom Sheet ─────────────────────────────────────────────────────────
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_r2XL)),
      ),
      modalBarrierColor: const Color(0x66000000), // 40 % black
      dragHandleColor: LightColors.outlineVariant,
      dragHandleSize: const Size(40, 4),
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: double.infinity),
    ),

    // ── Dialog ───────────────────────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x1F000000), // 12 % black
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_r2XL)),
      ),
      titleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 15,
        height: 1.55,
      ),
    ),

    // ── Snack Bar ────────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LightColors.inverseSurface,
      contentTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: LightColors.inversePrimary,
      actionBackgroundColor: Colors.transparent,
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),

    // ── Chip ─────────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: LightColors.surfaceContainerHighest,
      selectedColor: LightColors.primaryContainer,
      disabledColor: LightColors.surfaceContainerHigh,
      labelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onPrimaryContainer,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      side: const BorderSide(color: LightColors.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rS)),
      ),
      elevation: 0,
      pressElevation: 0,
      showCheckmark: true,
      checkmarkColor: LightColors.primary,
    ),

    // ── Divider ──────────────────────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: LightColors.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    // ── List Tile ────────────────────────────────────────────────────────────
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      iconColor: LightColors.onSurfaceVariant,
      textColor: LightColors.onSurface,
      tileColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      minLeadingWidth: 24,
      horizontalTitleGap: 12,
      titleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      subtitleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 13,
        height: 1.4,
      ),
    ),

    // ── Switch ───────────────────────────────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.primary;
        return LightColors.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return LightColors.primaryContainer;
        }
        return LightColors.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return Colors.transparent;
        return LightColors.outline;
      }),
    ),

    // ── Checkbox ─────────────────────────────────────────────────────────────
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.primary;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(LightColors.onPrimary),
      side: const BorderSide(color: LightColors.outline, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
    ),

    // ── Radio ────────────────────────────────────────────────────────────────
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.primary;
        return LightColors.outline;
      }),
    ),

    // ── Slider ───────────────────────────────────────────────────────────────
    sliderTheme: SliderThemeData(
      activeTrackColor: LightColors.primary,
      inactiveTrackColor: LightColors.surfaceContainerHighest,
      thumbColor: LightColors.primary,
      overlayColor: LightColors.primary.withValues(alpha: .10), // primary @ 10 %
      valueIndicatorColor: LightColors.primary,
      valueIndicatorTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onPrimary,
      ),
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    ),

    // ── Tooltip ──────────────────────────────────────────────────────────────
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: LightColors.inverseSurface,
        borderRadius: BorderRadius.all(Radius.circular(_rS)),
      ),
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onInverseSurface,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),

    // ── Popup Menu ───────────────────────────────────────────────────────────
    popupMenuTheme: PopupMenuThemeData(
      color: LightColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x14000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rL)),
      ),
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      position: PopupMenuPosition.under,
    ),

    // ── Search Bar ───────────────────────────────────────────────────────────
    searchBarTheme: SearchBarThemeData(
      backgroundColor: WidgetStateProperty.all(LightColors.surfaceContainerLowest),
      elevation: WidgetStateProperty.all(0),
      shadowColor: WidgetStateProperty.all(Colors.transparent),
      side: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.focused)) {
          return const BorderSide(color: LightColors.primary, width: 2);
        }
        return const BorderSide(color: LightColors.outlineVariant);
      }),
      shape: WidgetStateProperty.all(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 16),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: "Vazir",
          color: LightColors.onSurface,
          fontSize: 15,
        ),
      ),
      hintStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: "Vazir",
          color: LightColors.onSurfaceVariant,
          fontSize: 15,
        ),
      ),
    ),

    // ── Drawer ───────────────────────────────────────────────────────────────
    drawerTheme: DrawerThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(_r2XL)),
      ),
    ),

    // ── Badge ────────────────────────────────────────────────────────────────
    badgeTheme: const BadgeThemeData(
      backgroundColor: LightColors.error,
      textColor: LightColors.onError,
      smallSize: 6,
      largeSize: 18,
      textStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),

    // ── Progress Indicator ───────────────────────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: LightColors.primary,
      linearTrackColor: LightColors.primaryContainer,
      circularTrackColor: LightColors.primaryContainer,
      linearMinHeight: 4,
      refreshBackgroundColor: LightColors.surface,
    ),

    // ── Data Table ───────────────────────────────────────────────────────────
    dataTableTheme: const DataTableThemeData(
      headingRowHeight: 52,
      dataRowMinHeight: 48,
      dataRowMaxHeight: 64,
      headingTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      dataTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 14,
      ),
      dividerThickness: 1,
      columnSpacing: 24,
      horizontalMargin: 16,
    ),

    // ── Expansion Tile ───────────────────────────────────────────────────────
    expansionTileTheme: ExpansionTileThemeData(
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      iconColor: LightColors.primary,
      collapsedIconColor: LightColors.onSurfaceVariant,
      textColor: LightColors.onSurface,
      collapsedTextColor: LightColors.onSurface,
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
    ),

    // ── Text Selection ───────────────────────────────────────────────────────
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: LightColors.primary,
      selectionColor: LightColors.primary.withValues(alpha: .20), // primary @ 20 %
      selectionHandleColor: LightColors.primary,
    ),

    // ── Scrollbar ────────────────────────────────────────────────────────────
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.dragged)) return LightColors.primary;
        if (s.contains(WidgetState.hovered)) return LightColors.outline;
        return LightColors.outlineVariant;
      }),
      trackColor: WidgetStateProperty.all(Colors.transparent),
      trackBorderColor: WidgetStateProperty.all(Colors.transparent),
      radius: const Radius.circular(_rXS),
      thickness: WidgetStateProperty.all(6),
      crossAxisMargin: 2,
      mainAxisMargin: 4,
      interactive: true,
    ),

    // ── Bottom Navigation Bar (legacy widget, still in use) ─────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      elevation: 0,
      selectedItemColor: LightColors.primary,
      unselectedItemColor: LightColors.onSurfaceVariant,
      selectedIconTheme: IconThemeData(color: LightColors.primary, size: 22),
      unselectedIconTheme: IconThemeData(
        color: LightColors.onSurfaceVariant,
        size: 22,
      ),
      selectedLabelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),

    // ── Bottom App Bar ───────────────────────────────────────────────────────
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: LightColors.surfaceContainerLowest,
      elevation: 2,
      shadowColor: Color(0x14000000),
      surfaceTintColor: Colors.transparent,
      height: 64,
      padding: EdgeInsets.zero,
    ),

    // ── Navigation Drawer (M3) ───────────────────────────────────────────────
    navigationDrawerTheme: NavigationDrawerThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: LightColors.primaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rXL)),
      ),
      iconTheme: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const IconThemeData(color: LightColors.onPrimaryContainer);
        }
        return const IconThemeData(color: LightColors.onSurfaceVariant);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: "Vazir",
            color: LightColors.onPrimaryContainer,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(
          fontFamily: "Vazir",
          color: LightColors.onSurfaceVariant,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        );
      }),
    ),

    // ── Segmented Button (M3) ────────────────────────────────────────────────
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return LightColors.primary;
          return LightColors.surfaceContainerLowest;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return LightColors.onPrimary;
          return LightColors.onSurfaceVariant;
        }),
        side: WidgetStateProperty.all(
          const BorderSide(color: LightColors.outlineVariant),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rM)),
          ),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: "Vazir",
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),

    // ── Toggle Buttons (legacy) ──────────────────────────────────────────────
    toggleButtonsTheme: ToggleButtonsThemeData(
      color: LightColors.onSurfaceVariant,
      selectedColor: LightColors.onPrimary,
      fillColor: LightColors.primary,
      disabledColor: LightColors.onSurfaceVariant.withValues(alpha: .38),
      borderColor: LightColors.outlineVariant,
      selectedBorderColor: LightColors.primary,
      borderRadius: BorderRadius.circular(_rM),
      borderWidth: 1,
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
    ),

    // ── Dropdown Menu (M3) ────────────────────────────────────────────────────
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurface,
        fontSize: 15,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LightColors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(_rM)),
          borderSide: const BorderSide(color: LightColors.outlineVariant),
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStateProperty.all(LightColors.surfaceContainerLowest),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        elevation: WidgetStateProperty.all(3),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rL)),
            side: const BorderSide(color: LightColors.outlineVariant),
          ),
        ),
      ),
    ),

    // ── Menu / MenuBar / MenuButton (M3) ─────────────────────────────────────
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(LightColors.surfaceContainerLowest),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        elevation: WidgetStateProperty.all(3),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rL)),
            side: const BorderSide(color: LightColors.outlineVariant),
          ),
        ),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(LightColors.onSurface),
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: "Vazir",
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
    menuBarTheme: MenuBarThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(LightColors.surfaceContainerLowest),
        elevation: WidgetStateProperty.all(0),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rM)),
            side: const BorderSide(color: LightColors.outlineVariant),
          ),
        ),
      ),
    ),

    // ── Material Banner ──────────────────────────────────────────────────────
    bannerTheme: const MaterialBannerThemeData(
      backgroundColor: LightColors.secondaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      contentTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSecondaryContainer,
        fontSize: 14,
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      leadingPadding: EdgeInsets.only(right: 12),
    ),

    // ── Date Picker (M3) ──────────────────────────────────────────────────────
    datePickerTheme: DatePickerThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_r2XL)),
      ),
      headerBackgroundColor: LightColors.primary,
      headerForegroundColor: LightColors.onPrimary,
      dayForegroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.onPrimary;
        return LightColors.onSurface;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.primary;
        return Colors.transparent;
      }),
      todayForegroundColor: WidgetStateProperty.all(LightColors.primary),
      todayBorder: const BorderSide(color: LightColors.primary, width: 1),
      yearForegroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.onPrimary;
        return LightColors.onSurface;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return LightColors.primary;
        return Colors.transparent;
      }),
      rangePickerBackgroundColor: LightColors.surfaceContainerLowest,
      rangeSelectionBackgroundColor: LightColors.primaryContainer,
      dividerColor: LightColors.outlineVariant,
    ),

    // ── Time Picker (M3) ──────────────────────────────────────────────────────
    timePickerTheme: TimePickerThemeData(
      backgroundColor: LightColors.surfaceContainerLowest,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_r2XL)),
      ),
      dialBackgroundColor: LightColors.surfaceContainerHighest,
      dialHandColor: LightColors.primary,
      hourMinuteColor: LightColors.primaryContainer,
      hourMinuteTextColor: LightColors.onPrimaryContainer,
      dayPeriodColor: LightColors.primaryContainer,
      dayPeriodTextColor: LightColors.onPrimaryContainer,
      entryModeIconColor: LightColors.onSurfaceVariant,
      helpTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: LightColors.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
  return _applyDesign(base, design);
}

// ═════════════════════════════════════════════════════════════════════════════
// DARK THEME
// ═════════════════════════════════════════════════════════════════════════════

ThemeData buildDarkTheme([DesignConfig config = DesignConfig.approved]) {
  final design = AppDesignTheme(config);
  const palette = ColorScheme(
    brightness: Brightness.dark,
    primary: DarkColors.primary,
    onPrimary: DarkColors.onPrimary,
    primaryContainer: DarkColors.primaryContainer,
    onPrimaryContainer: DarkColors.onPrimaryContainer,
    secondary: DarkColors.secondary,
    onSecondary: DarkColors.onSecondary,
    secondaryContainer: DarkColors.secondaryContainer,
    onSecondaryContainer: DarkColors.onSecondaryContainer,
    tertiary: DarkColors.tertiary,
    onTertiary: DarkColors.onTertiary,
    tertiaryContainer: DarkColors.tertiaryContainer,
    onTertiaryContainer: DarkColors.onTertiaryContainer,
    error: DarkColors.error,
    onError: DarkColors.onError,
    errorContainer: DarkColors.errorContainer,
    onErrorContainer: DarkColors.onErrorContainer,
    surface: DarkColors.surface,
    onSurface: DarkColors.onSurface,
    surfaceDim: DarkColors.surfaceDim,
    surfaceBright: DarkColors.surfaceBright,
    surfaceContainerLowest: DarkColors.surfaceContainerLowest,
    surfaceContainerLow: DarkColors.surfaceContainerLow,
    surfaceContainer: DarkColors.surfaceContainer,
    surfaceContainerHigh: DarkColors.surfaceContainerHigh,
    surfaceContainerHighest: DarkColors.surfaceContainerHighest,
    onSurfaceVariant: DarkColors.onSurfaceVariant,
    outline: DarkColors.outline,
    outlineVariant: DarkColors.outlineVariant,
    shadow: DarkColors.shadow,
    scrim: DarkColors.scrim,
    inverseSurface: DarkColors.inverseSurface,
    onInverseSurface: DarkColors.onInverseSurface,
    inversePrimary: DarkColors.inversePrimary,
    primaryFixed: DarkColors.primaryFixed,
    onPrimaryFixed: DarkColors.onPrimaryFixed,
    secondaryFixed: DarkColors.secondaryFixed,
    onSecondaryFixed: DarkColors.onSecondaryFixed,
  );
  final cs = design.surfaces(palette);

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    fontFamily: "Vazir",
    textTheme: _kTextTheme,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,

    scaffoldBackgroundColor: cs.surface,

    // ── Legacy / global top-level colors ────────────────────────────────────
    primaryColor: DarkColors.primary,
    primaryColorLight: DarkColors.primaryContainer,
    primaryColorDark: DarkColors.onPrimaryContainer,
    canvasColor: cs.surface,
    dividerColor: DarkColors.outlineVariant,
    disabledColor: DarkColors.onSurfaceVariant.withValues(alpha: .38), // onSurfaceVariant @ 38 %
    focusColor: DarkColors.primary.withValues(alpha: .12), // primary @ 12 %
    hoverColor: DarkColors.onSurface.withValues(alpha: .04), // onSurface @ 4 %
    highlightColor: DarkColors.primary.withValues(alpha: .08), // primary @ 8 %
    splashColor: DarkColors.primary.withValues(alpha: .12), // primary @ 12 %
    hintColor: DarkColors.onSurfaceVariant,
    indicatorColor: DarkColors.primary,
    secondaryHeaderColor: DarkColors.primaryContainer,
    unselectedWidgetColor: DarkColors.onSurfaceVariant,
    shadowColor: DarkColors.shadow,
    splashFactory: InkRipple.splashFactory,
    applyElevationOverlayColor: true,

    // ── Global Icon Theme ────────────────────────────────────────────────────
    iconTheme: const IconThemeData(
      color: DarkColors.onSurfaceVariant,
      size: 22,
    ),
    primaryIconTheme: const IconThemeData(
      color: DarkColors.onPrimary,
      size: 22,
    ),

    // ── AppBar ───────────────────────────────────────────────────────────────
    appBarTheme: AppBarTheme(
      backgroundColor: DarkColors.surface,
      foregroundColor: DarkColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: const Color(0x29000000), // 16 % black
      surfaceTintColor: DarkColors.primary,
      titleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      iconTheme: const IconThemeData(
        color: DarkColors.onSurfaceVariant,
        size: 22,
      ),
      actionsIconTheme: const IconThemeData(
        color: DarkColors.onSurfaceVariant,
        size: 22,
      ),
      centerTitle: false,
    ),

    // ── Elevated Button ──────────────────────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DarkColors.primary,
        foregroundColor: DarkColors.onPrimary,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── Filled Button ────────────────────────────────────────────────────────
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DarkColors.primary,
        foregroundColor: DarkColors.onPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── Outlined Button ──────────────────────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DarkColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: const BorderSide(color: DarkColors.outline, width: 1.5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── Text Button ──────────────────────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DarkColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
        textStyle: const TextStyle(
          fontFamily: "Vazir",
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // ── FAB ──────────────────────────────────────────────────────────────────
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: DarkColors.primary,
      foregroundColor: DarkColors.onPrimary,
      elevation: 2,
      focusElevation: 4,
      hoverElevation: 4,
      highlightElevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rL)),
      ),
      extendedTextStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    ),

    // ── Icon Button ──────────────────────────────────────────────────────────
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: DarkColors.onSurfaceVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
      ),
    ),

    // ── Input Decoration ─────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DarkColors.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: BorderSide(color: DarkColors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
        borderSide: BorderSide(color: DarkColors.outlineVariant, width: 1),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
        borderSide: BorderSide(color: DarkColors.primary, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
        borderSide: BorderSide(color: DarkColors.error, width: 1),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
        borderSide: BorderSide(color: DarkColors.error, width: 2),
      ),
      hintStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 15,
      ),
      labelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 15,
      ),
      floatingLabelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.primary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      helperStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 12,
      ),
      errorStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.error,
        fontSize: 12,
      ),
    ),

    // ── Navigation Bar ───────────────────────────────────────────────────────
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: DarkColors.surface,
      indicatorColor: DarkColors.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 76,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      iconTheme: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const IconThemeData(color: DarkColors.primary, size: 22);
        }
        return const IconThemeData(
          color: DarkColors.onSurfaceVariant,
          size: 22,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: "Vazir",
            color: DarkColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(
          fontFamily: "Vazir",
          color: DarkColors.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        );
      }),
    ),

    // ── Navigation Rail ──────────────────────────────────────────────────────
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: DarkColors.surface,
      indicatorColor: DarkColors.primaryContainer,
      elevation: 0,
      minWidth: 72,
      minExtendedWidth: 200,
      labelType: NavigationRailLabelType.all,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      selectedIconTheme: const IconThemeData(
        color: DarkColors.primary,
        size: 22,
      ),
      unselectedIconTheme: const IconThemeData(
        color: DarkColors.onSurfaceVariant,
        size: 22,
      ),
      selectedLabelTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.primary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),

    // ── Tab Bar ──────────────────────────────────────────────────────────────
    tabBarTheme: const TabBarThemeData(
      indicatorColor: DarkColors.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: DarkColors.primary,
      unselectedLabelColor: DarkColors.onSurfaceVariant,
      labelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      dividerColor: DarkColors.outlineVariant,
    ),

    // ── Bottom Sheet ─────────────────────────────────────────────────────────
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: DarkColors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_r2XL)),
      ),
      modalBarrierColor: const Color(0x80000000), // 50 % black
      dragHandleColor: DarkColors.outlineVariant,
      dragHandleSize: const Size(40, 4),
      showDragHandle: true,
    ),

    // ── Dialog ───────────────────────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: DarkColors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x3D000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_r2XL)),
      ),
      titleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 15,
        height: 1.55,
      ),
    ),

    // ── Snack Bar ────────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DarkColors.inverseSurface,
      contentTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: DarkColors.inversePrimary,
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rM)),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),

    // ── Chip ─────────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: DarkColors.surfaceContainerHighest,
      selectedColor: DarkColors.primaryContainer,
      labelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onPrimaryContainer,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      side: const BorderSide(color: DarkColors.outlineVariant),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rS)),
      ),
      elevation: 0,
      pressElevation: 0,
      showCheckmark: true,
      checkmarkColor: DarkColors.primary,
    ),

    // ── Divider ──────────────────────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: DarkColors.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    // ── List Tile ────────────────────────────────────────────────────────────
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      iconColor: DarkColors.onSurfaceVariant,
      textColor: DarkColors.onSurface,
      tileColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
      minLeadingWidth: 24,
      horizontalTitleGap: 12,
      titleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      subtitleTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 13,
        height: 1.4,
      ),
    ),

    // ── Switch ───────────────────────────────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.primary;
        return DarkColors.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return DarkColors.primaryContainer;
        }
        return DarkColors.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return Colors.transparent;
        return DarkColors.outline;
      }),
    ),

    // ── Checkbox ─────────────────────────────────────────────────────────────
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.primary;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(DarkColors.onPrimary),
      side: const BorderSide(color: DarkColors.outline, width: 1.5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
    ),

    // ── Radio ────────────────────────────────────────────────────────────────
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.primary;
        return DarkColors.outline;
      }),
    ),

    // ── Slider ───────────────────────────────────────────────────────────────
    sliderTheme: SliderThemeData(
      activeTrackColor: DarkColors.primary,
      inactiveTrackColor: DarkColors.surfaceContainerHighest,
      thumbColor: DarkColors.primary,
      overlayColor: DarkColors.primary.withValues(alpha: .10), // primary @ 10 %
      valueIndicatorColor: DarkColors.primary,
      valueIndicatorTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onPrimary,
      ),
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    ),

    // ── Tooltip ──────────────────────────────────────────────────────────────
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: DarkColors.surfaceContainerHighest,
        borderRadius: const BorderRadius.all(Radius.circular(_rS)),
        border: Border.all(color: DarkColors.outlineVariant),
      ),
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),

    // ── Popup Menu ───────────────────────────────────────────────────────────
    popupMenuTheme: PopupMenuThemeData(
      color: DarkColors.surfaceContainerHighest,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shadowColor: const Color(0x3D000000),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(_rL)),
        side: BorderSide(color: DarkColors.outlineVariant, width: 1),
      ),
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      position: PopupMenuPosition.under,
    ),

    // ── Search Bar ───────────────────────────────────────────────────────────
    searchBarTheme: SearchBarThemeData(
      backgroundColor: WidgetStateProperty.all(
        DarkColors.surfaceContainerHighest,
      ),
      elevation: WidgetStateProperty.all(0),
      shadowColor: WidgetStateProperty.all(Colors.transparent),
      side: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.focused)) {
          return const BorderSide(color: DarkColors.primary, width: 2);
        }
        return const BorderSide(color: DarkColors.outlineVariant);
      }),
      shape: WidgetStateProperty.all(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_rM)),
        ),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 16),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: "Vazir",
          color: DarkColors.onSurface,
          fontSize: 15,
        ),
      ),
      hintStyle: WidgetStateProperty.all(
        const TextStyle(color: Color(0x66B5C6BE), fontSize: 15),
      ),
    ),

    // ── Drawer ───────────────────────────────────────────────────────────────
    drawerTheme: DrawerThemeData(
      backgroundColor: DarkColors.surfaceContainerHighest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(_r2XL)),
      ),
    ),

    // ── Badge ────────────────────────────────────────────────────────────────
    badgeTheme: const BadgeThemeData(
      backgroundColor: DarkColors.error,
      textColor: DarkColors.onError,
      smallSize: 6,
      largeSize: 18,
      textStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),

    // ── Progress Indicator ───────────────────────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: DarkColors.primary,
      linearTrackColor: DarkColors.primaryContainer,
      circularTrackColor: DarkColors.primaryContainer,
      linearMinHeight: 4,
      refreshBackgroundColor: DarkColors.surface,
    ),

    // ── Data Table ───────────────────────────────────────────────────────────
    dataTableTheme: const DataTableThemeData(
      headingRowHeight: 52,
      dataRowMinHeight: 48,
      dataRowMaxHeight: 64,
      headingTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      dataTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 14,
      ),
      dividerThickness: 1,
      columnSpacing: 24,
      horizontalMargin: 16,
    ),

    // ── Expansion Tile ───────────────────────────────────────────────────────
    expansionTileTheme: ExpansionTileThemeData(
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      iconColor: DarkColors.primary,
      collapsedIconColor: DarkColors.onSurfaceVariant,
      textColor: DarkColors.onSurface,
      collapsedTextColor: DarkColors.onSurface,
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rM)),
      ),
    ),

    // ── Text Selection ───────────────────────────────────────────────────────
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: DarkColors.primary,
      selectionColor: DarkColors.primary.withValues(alpha: .20), // primary @ 20 %
      selectionHandleColor: DarkColors.primary,
    ),

    // ── Scrollbar ────────────────────────────────────────────────────────────
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.dragged)) return DarkColors.primary;
        if (s.contains(WidgetState.hovered)) return DarkColors.outline;
        return DarkColors.outlineVariant;
      }),
      trackColor: WidgetStateProperty.all(Colors.transparent),
      trackBorderColor: WidgetStateProperty.all(Colors.transparent),
      radius: const Radius.circular(_rXS),
      thickness: WidgetStateProperty.all(6),
      crossAxisMargin: 2,
      mainAxisMargin: 4,
      interactive: true,
    ),

    // ── Bottom Navigation Bar (legacy widget, still in use) ─────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: DarkColors.surface,
      elevation: 0,
      selectedItemColor: DarkColors.primary,
      unselectedItemColor: DarkColors.onSurfaceVariant,
      selectedIconTheme: IconThemeData(color: DarkColors.primary, size: 22),
      unselectedIconTheme: IconThemeData(
        color: DarkColors.onSurfaceVariant,
        size: 22,
      ),
      selectedLabelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: "Vazir",
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),

    // ── Bottom App Bar ───────────────────────────────────────────────────────
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: DarkColors.surfaceContainerHighest,
      elevation: 2,
      shadowColor: Color(0x29000000),
      surfaceTintColor: Colors.transparent,
      height: 64,
      padding: EdgeInsets.zero,
    ),

    // ── Navigation Drawer (M3) ───────────────────────────────────────────────
    navigationDrawerTheme: NavigationDrawerThemeData(
      backgroundColor: DarkColors.surfaceContainerHighest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: DarkColors.primaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_rXL)),
      ),
      iconTheme: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const IconThemeData(color: DarkColors.onPrimaryContainer);
        }
        return const IconThemeData(color: DarkColors.onSurfaceVariant);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: "Vazir",
            color: DarkColors.onPrimaryContainer,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(
          fontFamily: "Vazir",
          color: DarkColors.onSurfaceVariant,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        );
      }),
    ),

    // ── Segmented Button (M3) ────────────────────────────────────────────────
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return DarkColors.primary;
          return DarkColors.surfaceContainerHighest;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return DarkColors.onPrimary;
          return DarkColors.onSurfaceVariant;
        }),
        side: WidgetStateProperty.all(
          const BorderSide(color: DarkColors.outlineVariant),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rM)),
          ),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: "Vazir",
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),

    // ── Toggle Buttons (legacy) ──────────────────────────────────────────────
    toggleButtonsTheme: ToggleButtonsThemeData(
      color: DarkColors.onSurfaceVariant,
      selectedColor: DarkColors.onPrimary,
      fillColor: DarkColors.primary,
      disabledColor: DarkColors.onSurfaceVariant.withValues(alpha: .38),
      borderColor: DarkColors.outlineVariant,
      selectedBorderColor: DarkColors.primary,
      borderRadius: BorderRadius.circular(_rM),
      borderWidth: 1,
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
    ),

    // ── Dropdown Menu (M3) ────────────────────────────────────────────────────
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurface,
        fontSize: 15,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DarkColors.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(_rM)),
          borderSide: const BorderSide(color: DarkColors.outlineVariant),
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStateProperty.all(
          DarkColors.surfaceContainerHighest,
        ),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        elevation: WidgetStateProperty.all(4),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rL)),
            side: const BorderSide(color: DarkColors.outlineVariant),
          ),
        ),
      ),
    ),

    // ── Menu / MenuBar / MenuButton (M3) ─────────────────────────────────────
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(
          DarkColors.surfaceContainerHighest,
        ),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        elevation: WidgetStateProperty.all(4),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rL)),
            side: const BorderSide(color: DarkColors.outlineVariant),
          ),
        ),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(DarkColors.onSurface),
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: "Vazir",
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
    menuBarTheme: MenuBarThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(
          DarkColors.surfaceContainerHighest,
        ),
        elevation: WidgetStateProperty.all(0),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_rM)),
            side: const BorderSide(color: DarkColors.outlineVariant),
          ),
        ),
      ),
    ),

    // ── Material Banner ──────────────────────────────────────────────────────
    bannerTheme: const MaterialBannerThemeData(
      backgroundColor: DarkColors.secondaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      contentTextStyle: TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSecondaryContainer,
        fontSize: 14,
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      leadingPadding: EdgeInsets.only(right: 12),
    ),

    // ── Date Picker (M3) ──────────────────────────────────────────────────────
    datePickerTheme: DatePickerThemeData(
      backgroundColor: DarkColors.surfaceContainerHighest,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_r2XL)),
      ),
      headerBackgroundColor: DarkColors.primaryContainer,
      headerForegroundColor: DarkColors.onPrimaryContainer,
      dayForegroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.onPrimary;
        return DarkColors.onSurface;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.primary;
        return Colors.transparent;
      }),
      todayForegroundColor: WidgetStateProperty.all(DarkColors.primary),
      todayBorder: const BorderSide(color: DarkColors.primary, width: 1),
      yearForegroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.onPrimary;
        return DarkColors.onSurface;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return DarkColors.primary;
        return Colors.transparent;
      }),
      rangePickerBackgroundColor: DarkColors.surfaceContainerHighest,
      rangeSelectionBackgroundColor: DarkColors.primaryContainer,
      dividerColor: DarkColors.outlineVariant,
    ),

    // ── Time Picker (M3) ──────────────────────────────────────────────────────
    timePickerTheme: TimePickerThemeData(
      backgroundColor: DarkColors.surfaceContainerHighest,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_r2XL)),
      ),
      dialBackgroundColor: DarkColors.surface,
      dialHandColor: DarkColors.primary,
      hourMinuteColor: DarkColors.primaryContainer,
      hourMinuteTextColor: DarkColors.onPrimaryContainer,
      dayPeriodColor: DarkColors.primaryContainer,
      dayPeriodTextColor: DarkColors.onPrimaryContainer,
      entryModeIconColor: DarkColors.onSurfaceVariant,
      helpTextStyle: const TextStyle(
        fontFamily: "Vazir",
        color: DarkColors.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
  return _applyDesign(base, design);
}

ThemeData _applyDesign(ThemeData base, AppDesignTheme design) {
  final config = design.config;
  final scheme = base.colorScheme;
  final cards = design.cards(scheme);
  final dark = base.brightness == Brightness.dark;

  TextStyle? text(TextStyle? style, {bool heading = false}) {
    if (style == null) return null;
    return style.copyWith(
      fontSize: style.fontSize == null
          ? null
          : style.fontSize! * config.textScale,
      fontWeight: heading && config.headingWeight != 600
          ? FontWeight.values[(config.headingWeight ~/ 100) - 1]
          : style.fontWeight,
    );
  }

  ButtonStyle? button(ButtonStyle? style) => style?.copyWith(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: design.controlRadius),
    ),
    minimumSize: WidgetStatePropertyAll(Size(48, config.controlHeight)),
    iconSize: WidgetStatePropertyAll(design.actionIconSize),
    textStyle: WidgetStateProperty.resolveWith(
      (states) => text(style.textStyle?.resolve(states)),
    ),
  );

  InputBorder? controlBorder(InputBorder? border) =>
      border is OutlineInputBorder
      ? border.copyWith(borderRadius: design.controlRadius)
      : border;

  final typography = base.textTheme;
  final input = base.inputDecorationTheme;
  final nav = base.navigationBarTheme;
  final rail = base.navigationRailTheme;
  final dialog = base.dialogTheme;
  final surface = design.cardColor(scheme);
  final navShape = RoundedRectangleBorder(borderRadius: design.controlRadius);

  return base.copyWith(
    extensions: [design],
    cardColor: surface,
    cardTheme: cards,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: scheme.surface,
      titleTextStyle: text(base.appBarTheme.titleTextStyle, heading: true),
      iconTheme: base.appBarTheme.iconTheme?.copyWith(size: config.iconSize),
      actionsIconTheme: base.appBarTheme.actionsIconTheme?.copyWith(
        size: config.iconSize,
      ),
    ),
    textTheme: typography.copyWith(
      displayLarge: text(typography.displayLarge, heading: true),
      displayMedium: text(typography.displayMedium, heading: true),
      displaySmall: text(typography.displaySmall, heading: true),
      headlineLarge: text(typography.headlineLarge, heading: true),
      headlineMedium: text(typography.headlineMedium, heading: true),
      headlineSmall: text(typography.headlineSmall, heading: true),
      titleLarge: text(typography.titleLarge, heading: true),
      titleMedium: text(typography.titleMedium, heading: true),
      titleSmall: text(typography.titleSmall, heading: true),
      bodyLarge: text(typography.bodyLarge),
      bodyMedium: text(typography.bodyMedium),
      bodySmall: text(typography.bodySmall),
      labelLarge: text(typography.labelLarge),
      labelMedium: text(typography.labelMedium),
      labelSmall: text(typography.labelSmall),
    ),
    iconTheme: base.iconTheme.copyWith(size: config.iconSize),
    primaryIconTheme: base.primaryIconTheme.copyWith(size: config.iconSize),
    filledButtonTheme: FilledButtonThemeData(
      style: button(base.filledButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(base.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button(base.outlinedButtonTheme.style),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(base.textButtonTheme.style),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: base.iconButtonTheme.style?.copyWith(
        shape: WidgetStatePropertyAll(navShape),
      ),
    ),
    inputDecorationTheme: input.copyWith(
      fillColor: dark ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
      constraints: BoxConstraints(minHeight: config.controlHeight),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical:
            (input.contentPadding?.vertical ?? 28) / 2 +
            (config.controlHeight - 48) / 2,
      ),
      border: controlBorder(input.border),
      enabledBorder: controlBorder(input.enabledBorder),
      focusedBorder: controlBorder(input.focusedBorder),
      errorBorder: controlBorder(input.errorBorder),
      focusedErrorBorder: controlBorder(input.focusedErrorBorder),
      disabledBorder: controlBorder(input.disabledBorder),
      labelStyle: text(input.labelStyle),
      floatingLabelStyle: text(input.floatingLabelStyle),
      helperStyle: text(input.helperStyle),
      errorStyle: text(input.errorStyle),
      hintStyle: text(input.hintStyle),
    ),
    navigationBarTheme: nav.copyWith(
      backgroundColor: surface,
      height: config.navigation == DesignNavigation.compact
          ? design.navigationHeight
          : nav.height,
      indicatorShape: navShape,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) =>
            nav.iconTheme?.resolve(states)?.copyWith(size: config.iconSize),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text(nav.labelTextStyle?.resolve(states)),
      ),
    ),
    navigationRailTheme: rail.copyWith(
      backgroundColor: surface,
      minWidth: config.navigation == DesignNavigation.compact
          ? 64
          : rail.minWidth,
      indicatorShape: navShape,
      selectedIconTheme: rail.selectedIconTheme?.copyWith(
        size: config.iconSize,
      ),
      unselectedIconTheme: rail.unselectedIconTheme?.copyWith(
        size: config.iconSize,
      ),
      selectedLabelTextStyle: text(rail.selectedLabelTextStyle),
      unselectedLabelTextStyle: text(rail.unselectedLabelTextStyle),
    ),
    dialogTheme: dialog.copyWith(
      backgroundColor: surface,
      shape: design.dialogShape(),
      elevation: 2 + config.elevation,
      titleTextStyle: text(dialog.titleTextStyle, heading: true),
      contentTextStyle: text(dialog.contentTextStyle),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: surface,
      shape: design.dialogShape(sheet: true),
    ),
    datePickerTheme: base.datePickerTheme.copyWith(shape: design.dialogShape()),
    timePickerTheme: base.timePickerTheme.copyWith(shape: design.dialogShape()),
    listTileTheme: base.listTileTheme.copyWith(
      shape: navShape,
      minTileHeight: config.controlHeight,
    ),
    dataTableTheme: base.dataTableTheme.copyWith(
      dataRowMinHeight: config.controlHeight,
      dataRowMaxHeight: 64 + (config.controlHeight - 48),
      dataRowColor: config.rows == DesignRows.separated
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerLow,
            )
          : base.dataTableTheme.dataRowColor,
      dividerThickness: config.rows == DesignRows.separated
          ? config.borderWidth
          : base.dataTableTheme.dividerThickness,
    ),
  );
}
