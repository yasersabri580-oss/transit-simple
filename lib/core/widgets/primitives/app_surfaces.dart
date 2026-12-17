import 'package:flutter/material.dart';

import '../app_tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;
  final String? semanticLabel;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final design = AppDesignTheme.of(context);
    final card = theme.extension<AppDesignTheme>() == null
        ? design.cards(cs)
        : theme.cardTheme;
    final shape = selected
        ? design.cardShape(cs, selected: true)
        : card.shape! as RoundedRectangleBorder;
    final content = Padding(
      padding: padding ?? design.surfacePadding,
      child: child,
    );
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      selected: selected,
      enabled: enabled,
      child: Card(
        color: selected ? cs.primaryContainer : color ?? card.color,
        elevation: selected ? 0 : card.elevation,
        shadowColor: card.shadowColor,
        surfaceTintColor: card.surfaceTintColor,
        margin: card.margin,
        clipBehavior: card.clipBehavior,
        shape: shape,
        child: onTap == null
            ? content
            : InkWell(
                onTap: enabled ? onTap : null,
                customBorder: shape,
                child: content,
              ),
      ),
    );
  }
}

class AppPanel extends StatelessWidget {
  const AppPanel({super.key, required this.child, this.padding, this.color});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final design = AppDesignTheme.of(context);
    return Material(
      color: color ?? design.panelColor(cs),
      shape: design.panelShape(cs),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding ?? design.surfacePadding, child: child),
    );
  }
}

class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent = 0, this.endIndent = 0});
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) =>
      Divider(indent: indent, endIndent: endIndent);
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.description,
    this.count,
    this.action,
    this.workspace = false,
    this.icon,
  });

  final String title;
  final String? description;
  final int? count;
  final Widget? action;

  /// Uses the full available width for a desktop table workspace.
  final bool workspace;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final heading = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: cs.primary),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(child: Text(title, style: tt.titleLarge)),
              if (count != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Badge(label: Text('$count')),
              ],
            ],
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              description!,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
    if (workspace) {
      return LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 520
            ? Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: heading,
                    ),
                  ),
                  if (action != null) ...[
                    const SizedBox(width: AppSpacing.md),
                    action!,
                  ],
                ],
              )
            : Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [heading, if (action != null) action!],
              ),
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [heading, if (action != null) action!],
    );
  }
}

class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.supportingText,
    this.toneColor,
    this.onTap,
  });
  final String label;
  final String value;
  final IconData icon;
  final String? supportingText;
  final Color? toneColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = toneColor ?? cs.primary;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tone.appOpacity(.12),
              borderRadius: AppDesignTheme.of(context).controlRadius,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: tone),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (supportingText != null)
                  Text(
                    supportingText!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppAlertCard extends StatelessWidget {
  const AppAlertCard({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline,
    this.action,
    this.danger = false,
  });
  final String title;
  final String message;
  final IconData icon;
  final Widget? action;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background = danger ? cs.errorContainer : cs.primaryContainer;
    final foreground = danger ? cs.onErrorContainer : cs.onPrimaryContainer;
    return Container(
      padding: AppDesignTheme.of(context).surfacePadding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(
          AppDesignTheme.of(context).config.cardRadius,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: foreground),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
