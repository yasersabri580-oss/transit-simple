import 'package:flutter/material.dart';

import '../app_tokens.dart';

enum AppButtonVariant { primary, secondary, tonal, outline, text, danger }

enum AppButtonSize { compact, normal, large }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.normal,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.fullWidth = false,
    this.tooltip,
    this.semanticLabel,
    this.autofocus = false,
    this.wrapLabel = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final bool fullWidth;
  final String? tooltip;
  final String? semanticLabel;
  final bool autofocus;
  final bool wrapLabel;

  EdgeInsetsGeometry get _padding => switch (size) {
    AppButtonSize.compact => const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
    AppButtonSize.normal => const EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 12,
    ),
    AppButtonSize.large => const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 15,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final design = AppDesignTheme.of(context);
    final variant =
        this.variant == AppButtonVariant.primary &&
            design.config.button == DesignButton.tonal
        ? AppButtonVariant.tonal
        : this.variant;
    final enabled = onPressed != null && !loading;
    final style = ButtonStyle(
      textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.labelLarge),
      padding: WidgetStatePropertyAll(_padding),
      minimumSize: WidgetStatePropertyAll(
        Size(AppTouchTarget.minimum, design.config.controlHeight - 4),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: design.controlRadius),
      ),
      backgroundColor: variant == AppButtonVariant.tonal
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? cs.onSurface.appOpacity(.12)
                  : cs.primaryContainer,
            )
          : variant == AppButtonVariant.danger
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? cs.onSurface.appOpacity(.12)
                  : cs.error,
            )
          : null,
      foregroundColor: variant == AppButtonVariant.tonal
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? cs.onSurface.appOpacity(.38)
                  : cs.onPrimaryContainer,
            )
          : variant == AppButtonVariant.danger
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? cs.onSurface.appOpacity(.38)
                  : cs.onError,
            )
          : null,
    );

    final moveIcon =
        design.config.icons == DesignIcons.trailing && trailingIcon == null;
    final leading = moveIcon ? null : icon;
    final trailing = moveIcon ? icon : trailingIcon;

    // Keep the label measured while saving so the footer never jumps in width.
    final content = Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          opacity: loading ? 0 : 1,
          duration: design.motion(context, 160),
          curve: design.motionCurve,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                Icon(leading, size: design.actionIconSize),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: wrapLabel ? 3 : null,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(trailing, size: design.actionIconSize),
              ],
            ],
          ),
        ),
        if (loading)
          Positioned.fill(
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: variant == AppButtonVariant.danger ? cs.onError : null,
                ),
              ),
            ),
          ),
      ],
    );

    Widget button = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => FilledButton(
        onPressed: enabled ? onPressed : null,
        autofocus: autofocus,
        style: style,
        child: content,
      ),
      AppButtonVariant.secondary => ElevatedButton(
        onPressed: enabled ? onPressed : null,
        autofocus: autofocus,
        style: style,
        child: content,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: enabled ? onPressed : null,
        autofocus: autofocus,
        style: style,
        child: content,
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: enabled ? onPressed : null,
        autofocus: autofocus,
        style: style,
        child: content,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: enabled ? onPressed : null,
        autofocus: autofocus,
        style: style,
        child: content,
      ),
    };

    if (fullWidth) button = SizedBox(width: double.infinity, child: button);
    button = Semantics(
      button: true,
      label: semanticLabel ?? label,
      enabled: enabled,
      child: button,
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

enum AppIconButtonVariant { normal, subtle, tonal, danger }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.semanticLabel,
    this.variant = AppIconButtonVariant.normal,
    this.selected = false,
    this.loading = false,
    this.autofocus = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final AppIconButtonVariant variant;
  final bool selected;
  final bool loading;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = switch (variant) {
      AppIconButtonVariant.danger => cs.error,
      _ when selected => cs.onPrimaryContainer,
      _ => cs.onSurfaceVariant,
    };
    final bg = switch (variant) {
      AppIconButtonVariant.tonal => cs.secondaryContainer,
      AppIconButtonVariant.subtle => cs.surfaceContainerHigh,
      AppIconButtonVariant.danger => cs.errorContainer,
      _ when selected => cs.primaryContainer,
      _ => Colors.transparent,
    };
    return Semantics(
      label: semanticLabel ?? tooltip,
      button: true,
      selected: selected,
      child: IconButton(
        onPressed: loading ? null : onPressed,
        autofocus: autofocus,
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(
          width: AppTouchTarget.preferred,
          height: AppTouchTarget.preferred,
        ),
        style: IconButton.styleFrom(backgroundColor: bg, foregroundColor: fg),
        icon: loading
            ? const SizedBox.square(
                dimension: 19,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
      ),
    );
  }
}
