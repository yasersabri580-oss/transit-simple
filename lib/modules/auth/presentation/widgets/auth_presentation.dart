import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/theme_builder/palettes/app_colors.dart';
import 'package:transit/theme_builder/theme/theme_cubit.dart';
import 'package:transit/theme_builder/theme/theme_state.dart';

/// Choose by the actual viewport and density, not the operating system.
class AuthBackgroundAsset {
  const AuthBackgroundAsset._();

  static String select(Size size, double density) {
    final ratio = size.width / math.max(size.height, 1);
    const profiles = [
      ('mobile-tall-9x20', 9 / 20, 720, 1600),
      ('mobile-9x16', 9 / 16, 720, 1280),
      ('tablet-portrait-3x4', 3 / 4, 768, 1024),
      ('tablet-landscape-4x3', 4 / 3, 1024, 768),
      ('desktop-16x10', 16 / 10, 1440, 900),
      ('desktop-16x9', 16 / 9, 1920, 1080),
      ('ultrawide-21x9', 21 / 9, 1680, 720),
    ];
    final profile = profiles.reduce((a, b) =>
        (ratio - a.$2).abs() <= (ratio - b.$2).abs() ? a : b);
    final high = size.width * density > profile.$3 * 1.15 ||
        size.height * density > profile.$4 * 1.15;
    return 'Transity-Auth-Background-Kit-v1.0/${high ? 'assets' : 'web'}/auth-${profile.$1}.webp';
  }
}

/// Shared, public authentication surface. Never wrap signed-in application pages.
class AuthPresentation extends StatelessWidget {
  const AuthPresentation({super.key, required this.child});

  final Widget child;

  static bool usesWideLayout(Size size) =>
      size.width >= 1024 && size.width / math.max(size.height, 1) >= 1.25;

  // This is an image region, not a percentage constraint on the form.
  // Reserve visible artwork but allow the whole page to scroll.
  static double compactArtworkHeight(Size size) =>
      (size.height * .28).clamp(140.0, 300.0).toDouble();

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final wide = usesWideLayout(viewport);
    // Scaffold removes the consumed bottom inset from its body MediaQuery.
    // Read it here so the compact layout can react to the actual keyboard.
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: wide ? LightColors.onPrimaryContainer : colors.surface,
      body: wide
          ? _WideAuthLayout(viewport: viewport, child: child)
          : _CompactAuthLayout(
              viewport: viewport,
              keyboardVisible: keyboardVisible,
              child: child,
            ),
    );
  }
}

/// The image is shared by the wide background and the dedicated compact hero.
/// Only the visible region is used to choose a kit profile.
class _AuthArtwork extends StatelessWidget {
  const _AuthArtwork({
    required this.size,
    required this.imageKey,
    this.showHeading = false,
  });

  final Size size;
  final Key imageKey;
  final bool showHeading;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l = AppLocalizations.of(context)!;
    final asset = AuthBackgroundAsset.select(
      size,
      MediaQuery.devicePixelRatioOf(context),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          asset,
          key: imageKey,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: LightColors.onPrimaryContainer),
        ),
        if (dark) const ColoredBox(color: Color(0x66000000)),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [
                showHeading ? const Color(0x99002420) : const Color(0x38002420),
                const Color(0x00002420),
              ],
            ),
          ),
        ),
        if (showHeading)
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: Text(
                l.auth_loginHeroHeading,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _WideAuthLayout extends StatelessWidget {
  const _WideAuthLayout({required this.viewport, required this.child});
  final Size viewport;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: viewport.height,
          child: _AuthArtwork(
            size: viewport,
            imageKey: const ValueKey('auth-background'),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final usableHeight = math.max(
                0.0,
                constraints.maxHeight - AppSpacing.lg * 2,
              );
              return SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl * 2,
                  vertical: AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: usableHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1440),
                      child: Row(
                        key: const ValueKey('auth-wide-layout'),
                        textDirection: TextDirection.ltr,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 9,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: usableHeight),
                              child: Center(child: _AuthCard(child: child)),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(
                            flex: 11,
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: (usableHeight * .12)
                                    .clamp(AppSpacing.md, 100.0)
                                    .toDouble(),
                              ),
                              child: const _AuthHero(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// On phones, portrait tablets and narrow windows, artwork has its own space
/// above the opaque form. It is never hidden behind a floating card.
class _CompactAuthLayout extends StatelessWidget {
  const _CompactAuthLayout({
    required this.viewport,
    required this.keyboardVisible,
    required this.child,
  });
  final Size viewport;
  final bool keyboardVisible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final toolbarColor = dark
        ? colors.surfaceContainerLow
        : LightColors.onPrimaryContainer;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = keyboardVisible
              ? 0.0
              : AuthPresentation.compactArtworkHeight(viewport);
          return SingleChildScrollView(
            key: const ValueKey('auth-compact-scroll'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Material(
                    color: toolbarColor,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: _AuthToolbar(
                        foreground: dark ? colors.onSurface : Colors.white,
                        compact: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    key: const ValueKey('auth-compact-artwork-region'),
                    height: height,
                    child: height == 0
                        ? null
                        : _AuthArtwork(
                            size: Size(constraints.maxWidth, height),
                            imageKey: const ValueKey('auth-compact-artwork'),
                            showHeading: true,
                          ),
                  ),
                  // Keep the same form subtree mounted when the keyboard opens.
                  ColoredBox(
                    key: const ValueKey('auth-compact-form-surface'),
                    color: colors.surface,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 510),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.lg,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 510),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.extraLarge),
          border: Border.all(color: colors.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: .16),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthToolbar(foreground: colors.onSurface),
            const SizedBox(height: AppSpacing.lg),
            child,
          ],
        ),
      ),
    );
  }
}

/// Shared language and appearance controls, with device-wide persisted theme.
class _AuthToolbar extends StatelessWidget {
  const _AuthToolbar({required this.foreground, this.compact = false});
  final Color foreground;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      textDirection: TextDirection.ltr,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icon/icon.png',
              width: compact ? 32 : 40,
              height: compact ? 32 : 40,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                'Transity',
                style: (compact ? text.titleMedium : text.titleLarge)?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
        Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          children: [
            _AuthThemeToggle(foreground: foreground),
            const SizedBox(width: AppSpacing.xs),
            Flexible(child: _AuthLanguageMenu(foreground: foreground, compact: compact)),
          ],
        ),
      ],
    );
  }
}

class _AuthThemeToggle extends StatelessWidget {
  const _AuthThemeToggle({required this.foreground});
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<ThemeCubit>().state.variant == ThemeVariant.dark;
    final locale = Localizations.localeOf(context).languageCode;
    final tooltip = switch (locale) {
      'fa' => dark ? 'حالت روشن' : 'حالت تاریک',
      'pa' || 'ps' => dark ? 'روښانه بڼه' : 'تیاره بڼه',
      _ => dark ? 'Light mode' : 'Dark mode',
    };
    return IconButton(
      key: const ValueKey('auth-theme-toggle'),
      tooltip: tooltip,
      constraints: const BoxConstraints(
        minWidth: AppTouchTarget.minimum,
        minHeight: AppTouchTarget.minimum,
      ),
      style: IconButton.styleFrom(
        foregroundColor: foreground,
        side: BorderSide(color: foreground.withValues(alpha: .35)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.extraLarge),
        ),
      ),
      onPressed: () => context.read<ThemeCubit>().toggle(),
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20),
    );
  }
}

class _AuthLanguageMenu extends StatelessWidget {
  const _AuthLanguageMenu({required this.foreground, this.compact = false});
  final Color foreground;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final language = context.watch<LanguageCubit>();
    final code = language.state.locale.languageCode;
    final selected = code == 'ps' ? 'pa' : code;
    final options = [('fa', l.auth_dari), ('pa', l.auth_pashto), ('en', l.auth_english)];
    final name = options.where((v) => v.$1 == selected).firstOrNull?.$2 ?? l.auth_dari;
    return PopupMenuButton<String>(
      key: const ValueKey('auth-language-menu'),
      tooltip: l.auth_language,
      initialValue: selected,
      position: PopupMenuPosition.under,
      onSelected: (value) async {
        try {
          await language.changeLanguage(value);
          await language.changeDirection(
            value == 'en' ? TextDirection.ltr : TextDirection.rtl,
          );
        } catch (_) {
          // An optional preference must not prevent authentication.
        }
      },
      itemBuilder: (_) => [
        for (final option in options)
          PopupMenuItem(value: option.$1, child: Text(option.$2)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTouchTarget.minimum),
        padding: EdgeInsets.symmetric(horizontal: compact ? AppSpacing.xs : AppSpacing.sm),
        decoration: BoxDecoration(
          border: Border.all(color: foreground.withValues(alpha: .35)),
          borderRadius: BorderRadius.circular(AppRadius.extraLarge),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language_rounded, size: 19, color: foreground),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(child: Text(name, overflow: TextOverflow.ellipsis, style: TextStyle(color: foreground))),
            Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: foreground),
          ],
        ),
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    const shadow = [Shadow(color: Color(0xA0002420), blurRadius: 8)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l.auth_loginHeroHeading,
          textAlign: TextAlign.center,
          style: text.headlineLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            shadows: shadow,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l.auth_loginHeroDescription,
          textAlign: TextAlign.center,
          style: text.titleMedium?.copyWith(
            color: Colors.white,
            shadows: shadow,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final item in [
              (Icons.local_shipping_outlined, l.auth_loginFeatureTrips),
              (Icons.inventory_2_outlined, l.auth_loginFeatureShipments),
              (Icons.bar_chart_rounded, l.auth_loginFeatureAccounts),
            ])
              Container(
                constraints: const BoxConstraints(minWidth: 104),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: const Color(0x24002420),
                  border: Border.all(color: Colors.white38),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.$1, color: Colors.white, size: 28),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.$2,
                      style: text.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
