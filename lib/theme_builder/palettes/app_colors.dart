// TRANSITY THEME BUILDER — VERSION: 4.0.0
// Brand source: brand/Transity-Brand-Kit-v4.0/brand.json (#00866A).
// Accessible UI tones are separate from the unmodified official logo color.
// Finance operation identities are owned by FinanceSemanticPalette, not this file.

import 'package:flutter/material.dart';

/// Canonical logo color; use primary/onPrimary for interactive controls.
abstract final class TransityBrandColors {
  static const Color emerald = Color(0xFF00866A);
}

/// Light palette.
abstract class LightColors {
  // ── Brand ─────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF00765C);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFD9F4EB);
  static const Color onPrimaryContainer = Color(0xFF005744);

  static const Color secondary = Color(0xFF48635B);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFDCEAE4);
  static const Color onSecondaryContainer = Color(0xFF203E34);

  static const Color tertiary = Color(0xFF466B78);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFD2EAF1);
  static const Color onTertiaryContainer = Color(0xFF183B46);

  // ── Error ─────────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFD93025);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFE8E6);
  static const Color onErrorContainer = Color(0xFF5C0010);

  // ── Surface hierarchy ────────────────────────────────────────────────────
  static const Color surface = Color(0xFFF7F9F8);
  static const Color onSurface = Color(0xFF17251F);

  static const Color surfaceDim = Color(0xFFD9E3DE);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F6F4);
  static const Color surfaceContainer = Color(0xFFEDF2EF);
  static const Color surfaceContainerHigh = Color(0xFFE6EDE9);

  /// Highest-contrast surface layer (used for hover rows, table stripes).
  static const Color surfaceContainerHighest = Color(0xFFDCE7E2);

  /// Standard muted text / icons on any surface.
  static const Color onSurfaceVariant = Color(0xFF465A52);

  // ── Outline ──────────────────────────────────────────────────────────────
  static const Color outline = Color(0xFF6D8278);
  static const Color outlineVariant = Color(0xFFD0DED7);

  // ── Inverse / scrim ──────────────────────────────────────────────────────
  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);
  static const Color inverseSurface = Color(0xFF25372F);
  static const Color onInverseSurface = Color(0xFFEAF2EE);
  static const Color inversePrimary = Color(0xFF5CD6B5);

  // ── Fixed (secondary-brand-adjacent) tokens ─────────────────────────────
  static const Color primaryFixed = Color(0xFFD9F4EB);
  static const Color onPrimaryFixed = Color(0xFF005744);
  static const Color secondaryFixed = Color(0xFFDCEAE4);
  static const Color onSecondaryFixed = Color(0xFF203E34);
}

/// Dark palette.
abstract class DarkColors {
  // ── Brand (dark-adapted) ──────────────────────────────────────────────────
  static const Color primary = Color(0xFF5CD6B5);
  static const Color onPrimary = Color(0xFF00382A);
  static const Color primaryContainer = Color(0xFF174B3B);
  static const Color onPrimaryContainer = Color(0xFFB9F2DD);

  static const Color secondary = Color(0xFFB6CFC4);
  static const Color onSecondary = Color(0xFF203E34);
  static const Color secondaryContainer = Color(0xFF354E44);
  static const Color onSecondaryContainer = Color(0xFFDCEAE4);

  static const Color tertiary = Color(0xFFB2D2DD);
  static const Color onTertiary = Color(0xFF183B46);
  static const Color tertiaryContainer = Color(0xFF30515D);
  static const Color onTertiaryContainer = Color(0xFFD2EAF1);

  // ── Error ─────────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  // ── Surface hierarchy ─────────────────────────────────────────────────────
  /// Near-black charcoal with a restrained emerald undertone.
  static const Color surface = Color(0xFF101816);
  static const Color onSurface = Color(0xFFDCE7E2);

  static const Color surfaceDim = Color(0xFF101816);
  static const Color surfaceBright = Color(0xFF34473E);
  static const Color surfaceContainerLowest = Color(0xFF0B1210);
  static const Color surfaceContainerLow = Color(0xFF1A2621);
  static const Color surfaceContainer = Color(0xFF202E27);
  static const Color surfaceContainerHigh = Color(0xFF28382F);

  /// Elevated surface — cards, sidebars, modals.
  static const Color surfaceContainerHighest = Color(0xFF34453C);

  static const Color onSurfaceVariant = Color(0xFFB5C6BE);

  // ── Outline ──────────────────────────────────────────────────────────────
  static const Color outline = Color(0xFF879C92);
  static const Color outlineVariant = Color(0xFF34463D);

  // ── Inverse / scrim ──────────────────────────────────────────────────────
  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);
  static const Color inverseSurface = Color(0xFFDCE7E2);
  static const Color onInverseSurface = Color(0xFF25372F);
  static const Color inversePrimary = Color(0xFF00765C);

  // ── Fixed (secondary-brand-adjacent) tokens ─────────────────────────────
  static const Color primaryFixed = Color(0xFFD9F4EB);
  static const Color onPrimaryFixed = Color(0xFF005744);
  static const Color secondaryFixed = Color(0xFFDCEAE4);
  static const Color onSecondaryFixed = Color(0xFF203E34);
}
