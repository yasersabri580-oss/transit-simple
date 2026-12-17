import 'package:flutter/material.dart';

import '../../responsive/responsive_helper.dart';
import '../app_tokens.dart';

class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.safeArea = true,
  });
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final content = safeArea ? SafeArea(child: body) : body;
    return Scaffold(
      appBar: appBar,
      body: content,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      backgroundColor: backgroundColor,
    );
  }
}

class AppResponsiveContent extends StatelessWidget {
  const AppResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = 1280,
    this.compactPadding = AppSpacing.sm,
    this.mediumPadding = AppSpacing.md,
    this.expandedPadding = AppSpacing.lg,
    this.bottomPadding,
  });
  final Widget child;
  final double maxWidth;
  final double compactPadding;
  final double mediumPadding;
  final double expandedPadding;

  /// Optional override for content embedded above an existing navigation bar.
  final double? bottomPadding;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper.of(context);
    final padding = responsive.adaptive(
      compact: compactPadding,
      medium: mediumPadding,
      expanded: expandedPadding,
    );
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            padding,
            padding,
            padding,
            bottomPadding ?? padding,
          ),
          child: child,
        ),
      ),
    );
  }
}
