import 'package:flutter/material.dart';

class AppBarDoubleTapDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onDoubleTap;

  const AppBarDoubleTapDetector({
    super.key,
    required this.child,
    required this.onDoubleTap,
  });

  @override
  State<AppBarDoubleTapDetector> createState() =>
      _AppBarDoubleTapDetectorState();
}

class _AppBarDoubleTapDetectorState
    extends State<AppBarDoubleTapDetector> {
  DateTime? _lastTap;
  Offset? _lastPosition;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        final now = DateTime.now();

        if (_lastTap != null && _lastPosition != null) {
          final timeDiff = now.difference(_lastTap!);
          final distance = (event.position - _lastPosition!).distance;

          if (timeDiff <= const Duration(milliseconds: 300) &&
              distance <= 30) {
            widget.onDoubleTap();

            // reset so triple tap does not trigger twice
            _lastTap = null;
            _lastPosition = null;
            return;
          }
        }

        _lastTap = now;
        _lastPosition = event.position;
      },
      child: widget.child,
    );
  }
}