import 'package:flutter/material.dart';

import 'auth_bottom_rounded_clipper.dart';

/// The blue top-header used by the **compact (phone)** login screen.
///
/// Renders a full-width container coloured [ColorScheme.primary], clipped with
/// [AuthBottomRoundedClipper], and containing:
/// - The "Transity" brand title (top-start).
/// - An optional decorative [imagePath] asset (lower-left area).
/// - An optional [pageTitle] label (bottom-end corner).
///
/// All text and icon colours are sourced from [ColorScheme.onPrimary] so this
/// header adapts correctly to any branded primary colour and to dark mode —
/// no `Colors.white` hardcoding.
///
/// On tablets and desktop, [LoginPage] renders its own branding panel instead
/// of this component, so [AuthHeader] is intentionally compact-only.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    this.imagePath,
    this.pageTitle,
    this.heightFactor = 0.34,
  });

  /// Asset path for the decorative graphic (e.g. the hand illustration).
  final String? imagePath;

  /// Label shown in the bottom-end corner (e.g. "Log In").
  final String? pageTitle;

  /// Fraction of the screen height the header occupies. Default is 34 %.
  final double heightFactor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);

    // Clamp so text stays readable on both tiny phones and large tablets
    // that still use this header (e.g. portrait mode on a small tablet).
    final brandFontSize = (size.width * 0.088).clamp(20.0, 36.0);
    final pageTitleFontSize = (size.width * 0.10).clamp(24.0, 42.0);

    return ClipPath(
      clipper: const AuthBottomRoundedClipper(),
      child: Container(
        width: double.infinity,
        color: colorScheme.primary,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: size.height * heightFactor,
            child: Stack(
              children: [
                // Brand title — top left
                Positioned(
                  top: 16,
                  left: 20,
                  child: Text(
                    'Transity',
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: brandFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Optional decorative illustration — bottom-left area
                if (imagePath != null)
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: size.width * 0.2,
                    child: Image.asset(
                      imagePath!,
                      height: size.height * 0.20,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                    ),
                  ),

                // Optional page label — bottom right
                if (pageTitle != null)
                  Positioned(
                    bottom: 20,
                    right: 16,
                    child: Text(
                      pageTitle!,
                      style: TextStyle(
                        color: colorScheme.onPrimary,
                        fontSize: pageTitleFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
