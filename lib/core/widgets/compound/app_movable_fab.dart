import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The dashboard supplies one operation action for its main destinations.
/// Nested page actions stay available when those pages are opened elsewhere.
class AppPageFabScope extends InheritedWidget {
  const AppPageFabScope({
    super.key,
    required super.child,
    this.suppress = true,
  });
  final bool suppress;
  static bool suppressed(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppPageFabScope>()?.suppress ??
      false;
  @override
  bool updateShouldNotify(AppPageFabScope oldWidget) =>
      oldWidget.suppress != suppress;
}

/// A page action whose physical position is supplied and saved by its owner.
/// [position] uses normalized coordinates so it survives window resizing.
class AppMovableFab extends StatefulWidget {
  const AppMovableFab({
    super.key,
    required this.child,
    required this.icon,
    required this.tooltip,
    required this.moveHint,
    required this.heroTag,
    required this.onPressed,
    required this.onMoved,
    this.position,
    this.enabled = true,
    this.buttonBuilder,
    this.buttonSize = const Size(56, 56),
    this.contentPadding = const EdgeInsets.all(16),
    this.fallbackPosition,
  });

  final Widget child;
  final bool enabled;
  final IconData icon;
  final String tooltip;
  final String moveHint;
  final Object heroTag;
  final VoidCallback onPressed;
  final ValueChanged<Offset> onMoved;
  final Offset? position;
  final Widget Function(VoidCallback onPressed)? buttonBuilder;
  final Size buttonSize;
  final EdgeInsets contentPadding;
  final Offset? fallbackPosition;

  @override
  State<AppMovableFab> createState() => _AppMovableFabState();
}

class _AppMovableFabState extends State<AppMovableFab> {
  Offset? _workingPosition;
  Offset? _pointerStart;

  @override
  void didUpdateWidget(covariant AppMovableFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.position != widget.position) _workingPosition = null;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (boundsContext, constraints) {
      final width = math.max(
        0.0,
        constraints.maxWidth -
            widget.buttonSize.width -
            widget.contentPadding.horizontal,
      );
      final height = math.max(
        0.0,
        constraints.maxHeight -
            widget.buttonSize.height -
            widget.contentPadding.vertical,
      );
      final fallback =
          widget.fallbackPosition ??
          (Directionality.of(context) == TextDirection.rtl
              ? const Offset(0, 1)
              : const Offset(1, 1));
      final point = _workingPosition ?? widget.position ?? fallback;
      void move(Offset delta) => setState(() {
        final current = _workingPosition ?? point;
        _workingPosition = Offset(
          width == 0 ? 0 : (current.dx + delta.dx / width).clamp(0.0, 1.0),
          height == 0 ? 0 : (current.dy + delta.dy / height).clamp(0.0, 1.0),
        );
      });
      // This widget owns tap and pan. Descendant button tooltips must not join
      // the long-press arena and steal a touch drag (including custom buttons).
      final button =
          widget.buttonBuilder?.call(() {}) ??
          FloatingActionButton(
            heroTag: widget.heroTag,
            onPressed: () {},
            child: Icon(widget.icon),
          );
      return Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (widget.enabled && !AppPageFabScope.suppressed(context))
            Positioned(
              left:
                  widget.contentPadding.left + point.dx.clamp(0.0, 1.0) * width,
              top:
                  widget.contentPadding.top + point.dy.clamp(0.0, 1.0) * height,
              child: SizedBox(
                width: widget.buttonSize.width,
                height: widget.buttonSize.height,
                child: Tooltip(
                  message: widget.tooltip,
                  triggerMode: TooltipTriggerMode.manual,
                  ignorePointer: true,
                  child: GestureDetector(
                    key: ValueKey('movable-fab-control:${widget.heroTag}'),
                    onPanDown: (details) =>
                        _pointerStart = details.globalPosition,
                    onPanStart: (details) {
                      Tooltip.dismissAllToolTips();
                      move(
                        details.globalPosition -
                            (_pointerStart ?? details.globalPosition),
                      );
                    },
                    onPanUpdate: (details) => move(details.delta),
                    onPanEnd: (_) => widget.onMoved(_workingPosition ?? point),
                    child: Semantics(
                      button: true,
                      label: widget.tooltip,
                      hint: widget.moveHint,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: widget.onPressed,
                          customBorder: widget.buttonBuilder == null
                              ? const CircleBorder()
                              : null,
                          child: ExcludeSemantics(
                            child: IgnorePointer(child: button),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
