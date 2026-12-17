import 'package:flutter/material.dart';
import 'package:transit/l10n/app_localizations.dart';

import '../../responsive/responsive_helper.dart';
import '../app_error_boundary.dart';
import '../app_tokens.dart';
import '../primitives/app_button.dart';
import '../primitives/app_surfaces.dart';

class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    this.icon,
    this.actions = const [],
    this.maxWidth = 520,
    this.semanticLabel,
    this.centerTitle = false,
    this.decorateIcon = false,
  });
  final String title;
  final Widget content;
  final IconData? icon;
  final List<Widget> actions;
  final double maxWidth;
  final String? semanticLabel;
  final bool centerTitle;
  final bool decorateIcon;

  @override
  Widget build(BuildContext context) => Semantics(
    namesRoute: true,
    label: semanticLabel ?? title,
    child: AlertDialog(
      icon: icon == null
          ? null
          : decorateIcon
          ? Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: .4),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            )
          : Icon(icon),
      title: Text(title, textAlign: centerTitle ? TextAlign.center : null),
      // AlertDialog measures its content with IntrinsicWidth. Giving the
      // content a concrete width prevents responsive descendants such as
      // LayoutBuilder from being queried for unsupported intrinsic sizes.
      content: SizedBox(width: maxWidth, child: content),
      actions: actions,
    ),
  );
}

enum AppUnsavedChangesResult { continueEditing, discard }

abstract final class AppDialogs {
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
    IconData icon = Icons.help_outline,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: title,
        icon: icon,
        content: Text(message),
        actions: [
          AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: confirmLabel,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static Future<bool> destructive(
    BuildContext context, {
    required String title,
    required String message,
    required String cancelLabel,
    required String destructiveLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: title,
        icon: Icons.warning_amber_rounded,
        content: Text(message),
        actions: [
          AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: destructiveLabel,
            variant: AppButtonVariant.danger,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static Future<void> information(
    BuildContext context, {
    required String title,
    required String message,
    required String closeLabel,
    IconData icon = Icons.info_outline,
  }) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: title,
      icon: icon,
      content: Text(message),
      actions: [
        AppButton(
          label: closeLabel,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );

  static Future<AppUnsavedChangesResult> unsavedChanges(
    BuildContext context, {
    required String title,
    required String message,
    required String continueEditingLabel,
    required String discardLabel,
  }) async {
    final result = await showDialog<AppUnsavedChangesResult>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: title,
        icon: Icons.edit_note_outlined,
        content: Text(message),
        actions: [
          AppButton(
            label: continueEditingLabel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(AppUnsavedChangesResult.continueEditing),
          ),
          AppButton(
            label: discardLabel,
            variant: AppButtonVariant.danger,
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(AppUnsavedChangesResult.discard),
          ),
        ],
      ),
    );
    return result ?? AppUnsavedChangesResult.continueEditing;
  }
}

/// A modal, full-height desktop panel that does not resize the workspace.
/// Use the trailing edge so the persistent navigation remains visible.
abstract final class AppSidePanel {
  static Future<T?> present<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double maxWidth = 480,
  }) {
    final design = AppDesignTheme.of(context);
    final direction = Directionality.of(context);
    final themes = InheritedTheme.capture(
      from: context,
      to: Navigator.of(context).context,
    );
    final rtl = direction == TextDirection.rtl;
    return showGeneralDialog<T>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: .32),
      transitionDuration: design.motion(context, 220),
      pageBuilder: (context, animation, _) => themes.wrap(
        Directionality(
          textDirection: direction,
          child: SafeArea(
            child: Align(
              alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
              child: SlideTransition(
                position: animation
                    .drive(CurveTween(curve: design.motionCurve))
                    .drive(
                      Tween<Offset>(
                        begin: Offset(rtl ? -1 : 1, 0),
                        end: Offset.zero,
                      ),
                    ),
                child: SizedBox(
                  key: const ValueKey('app-side-panel'),
                  width: maxWidth,
                  height: double.infinity,
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    child: AppErrorBoundary(builder: builder),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (_, __, ___, child) => child,
    );
  }
}

class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.title,
    required this.body,
    this.titleBuilder,
    this.subtitle,
    this.titleStyle,
    this.icon,
    this.iconColor,
    this.headerActions = const [],
    this.actions,
    this.showClose = true,
    this.showHeaderDivider = true,
    this.expand = true,
    this.scrollBody = true,
    this.headerPanel = false,
    this.bodyPadding,
    this.actionsPadding = const EdgeInsets.all(AppSpacing.sm),
  });
  final String title;
  final String Function(BuildContext)? titleBuilder;
  final String? subtitle;
  final TextStyle? titleStyle;
  final IconData? icon;
  final Color? iconColor;
  final List<Widget> headerActions;
  final Widget body;
  final Widget? actions;
  final bool showClose;
  final bool showHeaderDivider;
  final bool expand;

  /// Disable when the body owns a viewport and pinned controls (e.g. a wizard).
  /// Such bodies must receive the remaining finite height, not scroll constraints.
  final bool scrollBody;
  final bool headerPanel;
  final EdgeInsetsGeometry? bodyPadding;
  final EdgeInsetsGeometry actionsPadding;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    String Function(BuildContext)? titleBuilder,
    String? subtitle,
    TextStyle? titleStyle,
    IconData? icon,
    Color? iconColor,
    List<Widget> headerActions = const [],
    required Widget body,
    Widget? actions,
    bool showClose = true,
    bool showHeaderDivider = true,
    bool expand = true,
    bool scrollBody = true,
    bool headerPanel = false,
    EdgeInsetsGeometry? bodyPadding,
    EdgeInsetsGeometry actionsPadding = const EdgeInsets.all(AppSpacing.sm),
    double desktopMaxWidth = 760,
  }) => present<T>(
    context,
    desktopMaxWidth: desktopMaxWidth,
    sheetAnimationStyle: AnimationStyle(
      duration: AppDesignTheme.of(context).motion(context, 250),
      reverseDuration: AppDesignTheme.of(context).motion(context, 200),
    ),
    builder: (_) => AppBottomSheet(
      title: title,
      titleBuilder: titleBuilder,
      subtitle: subtitle,
      titleStyle: titleStyle,
      icon: icon,
      iconColor: iconColor,
      headerActions: headerActions,
      body: body,
      actions: actions,
      showClose: showClose,
      showHeaderDivider: showHeaderDivider,
      expand: expand,
      scrollBody: scrollBody,
      headerPanel: headerPanel,
      bodyPadding: bodyPadding,
      actionsPadding: actionsPadding,
    ),
  );

  /// Opens an existing sheet body in a centered dialog at the desktop breakpoint.
  static Future<T?> present<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double desktopMaxWidth = 600,
    bool isDismissible = true,
    bool enableDrag = true,
    bool? showDragHandle = false,
    AnimationStyle? sheetAnimationStyle,
  }) {
    if (ResponsiveHelper.of(context).isExpanded) {
      return showDialog<T>(
        context: context,
        useRootNavigator: false,
        barrierDismissible: isDismissible,
        builder: (context) => Dialog(
          insetPadding: const EdgeInsets.all(AppSpacing.lg),
          constraints: BoxConstraints(
            maxWidth: desktopMaxWidth,
            maxHeight: 840,
          ),
          child: SizedBox(
            width: desktopMaxWidth,
            child: Builder(builder: builder),
          ),
        ),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle,
      sheetAnimationStyle: sheetAnimationStyle,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final desktopDialog = ModalRoute.of(context) is DialogRoute;
    final closeTooltip = AppLocalizations.of(context)?.sub_close ?? 'Close';
    final header = Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor == null
                  ? cs.primaryContainer.withValues(alpha: .35)
                  : iconColor!.withValues(alpha: .11),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(icon, color: iconColor ?? cs.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleBuilder?.call(context) ?? title,
                style:
                    titleStyle ??
                    (headerPanel
                        ? Theme.of(context).textTheme.titleMedium
                        : Theme.of(context).textTheme.titleLarge),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
        ...headerActions,
        if (showClose)
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            tooltip: closeTooltip,
            icon: const Icon(Icons.close),
          ),
      ],
    );
    final content = Column(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (!desktopDialog)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xs,
              bottom: AppSpacing.xxs,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: const SizedBox(width: 32, height: 4),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: headerPanel
              ? AppPanel(
                  color: cs.primaryContainer.withValues(alpha: .25),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: header,
                )
              : header,
        ),
        if (showHeaderDivider) const Divider(height: 1),
        Flexible(
          fit: expand ? FlexFit.tight : FlexFit.loose,
          child: scrollBody
              ? SingleChildScrollView(
                  padding:
                      bodyPadding ?? AppDesignTheme.of(context).surfacePadding,
                  child: body,
                )
              : Padding(
                  padding:
                      bodyPadding ?? AppDesignTheme.of(context).surfacePadding,
                  child: body,
                ),
        ),
        if (actions != null) ...[
          const Divider(height: 1),
          Material(
            color: cs.surfaceContainerLow,
            child: SafeArea(
              top: false,
              child: Padding(padding: actionsPadding, child: actions!),
            ),
          ),
        ],
      ],
    );
    if (desktopDialog) return content;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: expand
          ? FractionallySizedBox(heightFactor: .88, child: content)
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .88,
              ),
              child: content,
            ),
    );
  }
}
