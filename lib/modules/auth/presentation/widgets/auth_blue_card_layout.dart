import 'package:flutter/material.dart';

import 'auth_breakpoints.dart';

/// A layout scaffold shared by [UserRegisterPage] and [SignUpPage].
///
/// Renders a [ColorScheme.primary]-coloured background with the "KarSaz"
/// wordmark at the top, followed by a rounded-top surface card that fills
/// the remaining height. An optional [floatingWidget] straddles the
/// primary/card boundary (used for the logo badge on [UserRegisterPage]).
///
/// ## Scroll contract
/// This widget owns **the one and only** scroll view for the page. Callers
/// must NOT wrap [child] in another [SingleChildScrollView] or any other
/// scrollable — nesting two vertical scroll views produces an
/// unbounded-height layout error.
///
/// ## Responsive behaviour
/// | Factor   | Width      | Layout                                          |
/// |----------|------------|-------------------------------------------------|
/// | compact  | < 600 px   | Card fills the full width edge-to-edge          |
/// | medium   | 600–1023   | Card is centred and capped at [maxCardWidth]    |
/// | expanded | ≥ 1024 px  | Split-screen: branding panel left, card right   |
///
/// All colours come from the current [ThemeData] so this layout works
/// correctly in light mode, dark mode, and any custom branded theme.
class AuthBlueCardLayout extends StatelessWidget {
  const AuthBlueCardLayout({
    super.key,
    required this.child,
    this.floatingWidget,
    this.floatingWidgetTopOffset,
    this.cardTopPadding,
    this.maxCardWidth = 540,
  });

  /// Content rendered inside the card. Must **not** contain a scroll view.
  final Widget child;

  /// Widget absolutely positioned straddling the primary/card boundary.
  final Widget? floatingWidget;

  /// Distance from the top of the scaffold to [floatingWidget].
  /// Auto-calculated when null.
  final double? floatingWidgetTopOffset;

  /// Top padding inside the card's scroll area, leaving room for
  /// [floatingWidget] when present. Auto-calculated when null.
  final double? cardTopPadding;

  /// Maximum card width on the medium breakpoint. Has no effect on expanded,
  /// where the card fills the right panel up to this width.
  final double maxCardWidth;

  @override
  Widget build(BuildContext context) {
    final factor = AuthBreakpoints.of(context);

    return switch (factor) {
      AuthFormFactor.expanded => _ExpandedLayout(
        maxCardWidth: maxCardWidth,
        floatingWidget: floatingWidget,
        cardTopPadding: cardTopPadding,
        child: child,
      ),
      _ => _StackedLayout(
        maxCardWidth: maxCardWidth,
        floatingWidget: floatingWidget,
        floatingWidgetTopOffset: floatingWidgetTopOffset,
        cardTopPadding: cardTopPadding,
        child: child,
      ),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact & medium: blue header + rounded card underneath
// ─────────────────────────────────────────────────────────────────────────────

class _StackedLayout extends StatelessWidget {
  const _StackedLayout({
    required this.child,
    required this.maxCardWidth,
    this.floatingWidget,
    this.floatingWidgetTopOffset,
    this.cardTopPadding,
  });

  final Widget child;
  final double maxCardWidth;
  final Widget? floatingWidget;
  final double? floatingWidgetTopOffset;
  final double? cardTopPadding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaPadding = MediaQuery.paddingOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final bottomInset = mediaPadding.bottom;

    final hasFloating = floatingWidget != null;
    // Clamp brand title font to stay readable across all compact/medium widths.
    final titleFontSize = (screenWidth * 0.088).clamp(20.0, 34.0);

    Widget body = Column(
      children: [
        // Primary-coloured header with brand wordmark
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'KarSaz',
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        // Space so the floating widget can overlap the card boundary
        SizedBox(height: hasFloating ? 52.0 : 24.0),

        // Rounded-top card — fills all remaining space
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxCardWidth),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 24,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                // Single scroll surface — callers must not add another one.
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    cardTopPadding ?? (hasFloating ? 76.0 : 28.0),
                    24,
                    16 + bottomInset,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (!hasFloating) {
      return Scaffold(backgroundColor: colorScheme.primary, body: body);
    }

    final topOffset =
        floatingWidgetTopOffset ?? (mediaPadding.top + titleFontSize + 18 + 8);

    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: Stack(
        children: [
          body,
          Positioned(top: topOffset, left: 0, right: 0, child: floatingWidget!),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Expanded (≥ 1024 px): branding panel left, scrollable form right
// ─────────────────────────────────────────────────────────────────────────────

class _ExpandedLayout extends StatelessWidget {
  const _ExpandedLayout({
    required this.child,
    required this.maxCardWidth,
    this.floatingWidget,
    this.cardTopPadding,
  });

  final Widget child;
  final double maxCardWidth;
  final Widget? floatingWidget;
  final double? cardTopPadding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Row(
        children: [
          // ── Left: branding panel ─────────────────────────────────────
          Expanded(
            flex: 4,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary,
                    colorScheme.primary.withOpacity(0.84),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Subtle decorative circles
                  Positioned(
                    top: -70,
                    right: -70,
                    child: _DecorativeCircle(
                      size: 260,
                      color: colorScheme.onPrimary.withOpacity(0.05),
                    ),
                  ),
                  Positioned(
                    bottom: -100,
                    left: -80,
                    child: _DecorativeCircle(
                      size: 300,
                      color: colorScheme.onPrimary.withOpacity(0.04),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 36,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Logo + wordmark
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.onPrimary,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.12),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/icon/logo.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'KarSaz',
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          // Optional floating widget (e.g. logo badge)
                          if (floatingWidget != null) ...[
                            Center(child: floatingWidget!),
                            const SizedBox(height: 32),
                          ],

                          Text(
                            'Manage your business\nwith confidence.',
                            style: textTheme.headlineSmall?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'KarSaz gives you the tools to run smarter,\ngrow faster, and stay in control.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onPrimary.withOpacity(0.75),
                              height: 1.5,
                            ),
                          ),

                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Right: scrollable form ───────────────────────────────────
          Expanded(
            flex: 5,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxCardWidth),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      48,
                      cardTopPadding ?? 48,
                      48,
                      16 + bottomInset,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
