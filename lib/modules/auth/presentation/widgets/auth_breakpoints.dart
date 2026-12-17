import 'package:flutter/widgets.dart';

/// Material 3 adaptive layout breakpoints for the auth flow.
///
///   compact  < 600 px  → phones (portrait)
///   medium   600–1023  → phones (landscape), small / portrait tablets
///   expanded ≥ 1024 px → tablets (landscape), desktop, web
///
/// Prefer using [AuthBreakpoints.fromWidth] inside a [LayoutBuilder] so the
/// value reacts to the space actually available to the widget, not the raw
/// device screen width.
enum AuthFormFactor { compact, medium, expanded }

class AuthBreakpoints {
  const AuthBreakpoints._();

  static const double _medium = 600;
  static const double _expanded = 1024;

  /// Returns the [AuthFormFactor] for the current screen width.
  /// Use [fromWidth] inside a [LayoutBuilder] for more accuracy.
  static AuthFormFactor of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  /// Returns the [AuthFormFactor] from an explicit [width] (e.g. the
  /// `maxWidth` from a [BoxConstraints] inside [LayoutBuilder]).
  static AuthFormFactor fromWidth(double width) {
    if (width < _medium) return AuthFormFactor.compact;
    if (width < _expanded) return AuthFormFactor.medium;
    return AuthFormFactor.expanded;
  }
}
