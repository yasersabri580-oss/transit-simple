import 'package:flutter/material.dart';

/// A full-width primary action button that keeps its fixed height and shows
/// an inline [CircularProgressIndicator] while [isLoading] is true.
///
/// This avoids the jarring layout jump caused by swapping the whole button
/// row with a centred spinner (the previous pattern in LoginPage).
///
/// On desktop / web a subtle hover animation — slight scale and elevated
/// shadow — makes the button feel interactive. On mobile the [MouseRegion]
/// events are never fired by touch, so the animation is a harmless no-op.
///
/// All colours are resolved from the active [ThemeData] so this widget
/// works correctly in light mode, dark mode, and any branded colour scheme
/// without any hardcoded values.
class AuthLoadingButton extends StatefulWidget {
  const AuthLoadingButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.height = 50.0,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Optional leading icon shown next to the label.
  final IconData? icon;

  /// Button height in logical pixels (default 50).
  final double height;

  @override
  State<AuthLoadingButton> createState() => _AuthLoadingButtonState();
}

class _AuthLoadingButtonState extends State<AuthLoadingButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: widget.isLoading
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: (_hovered && !widget.isLoading) ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: SizedBox(
          width: double.infinity,
          height: widget.height,
          child: ElevatedButton(
            onPressed: widget.isLoading ? null : widget.onPressed,
            style: ElevatedButton.styleFrom(
              elevation: (_hovered && !widget.isLoading) ? 6 : 3,
              shadowColor: colorScheme.primary.withOpacity(0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: widget.isLoading
                  ? SizedBox(
                      key: const ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : Row(
                      key: const ValueKey('label'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
