import 'package:flutter/material.dart';

import '../../responsive/responsive_helper.dart';
import '../app_tokens.dart';
import '../primitives/app_button.dart';
import '../primitives/app_surfaces.dart';

class AppFormSection extends StatefulWidget {
  const AppFormSection({
    super.key,
    required this.title,
    required this.children,
    this.description,
    this.leadingIcon,
    this.trailingAction,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.requiredIndicator,
    this.errorCount = 0,
  });
  final String title;
  final String? description;
  final IconData? leadingIcon;
  final Widget? trailingAction;
  final bool collapsible;
  final bool initiallyExpanded;
  final String? requiredIndicator;
  final int errorCount;
  final List<Widget> children;

  @override
  State<AppFormSection> createState() => _AppFormSectionState();
}

class _AppFormSectionState extends State<AppFormSection> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final design = AppDesignTheme.of(context);
    final header = InkWell(
      onTap: widget.collapsible
          ? () => setState(() => _expanded = !_expanded)
          : null,
      borderRadius: design.controlRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            if (widget.leadingIcon != null) ...[
              Icon(widget.leadingIcon, color: cs.primary),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (widget.requiredIndicator != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          widget.requiredIndicator!,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                      if (widget.errorCount > 0) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Badge(
                          backgroundColor: cs.error,
                          label: Text('${widget.errorCount}'),
                        ),
                      ],
                    ],
                  ),
                  if (widget.description != null)
                    Text(
                      widget.description!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (widget.trailingAction != null) widget.trailingAction!,
            if (widget.collapsible)
              AnimatedRotation(
                turns: _expanded ? .5 : 0,
                duration: design.motion(context, 180),
                child: const Icon(Icons.expand_more),
              ),
          ],
        ),
      ),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: EdgeInsets.only(top: design.fieldSpacing(AppSpacing.md)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppDivider(),
                  const SizedBox(height: AppSpacing.md),
                  ...widget.children,
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: design.motion(context, 180),
          ),
        ],
      ),
    );
  }
}

class AppFormItem extends StatelessWidget {
  const AppFormItem({super.key, required this.child, this.span = 1});
  final Widget child;
  final int span;

  @override
  Widget build(BuildContext context) => child;
}

class AppResponsiveFormLayout extends StatelessWidget {
  const AppResponsiveFormLayout({
    super.key,
    required this.children,
    this.maxColumns = 2,
    this.compactColumns = 1,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.md,
  });
  final List<Widget> children;
  final int maxColumns;
  final int compactColumns;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper.of(context);
    final design = AppDesignTheme.of(context);
    final gap = design.fieldSpacing(spacing);
    final runGap = design.fieldSpacing(runSpacing);
    final largeText =
        MediaQuery.textScalerOf(context).scale(14) >
        20 / design.config.textScale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : responsive.screenWidth;
        final desiredColumns = responsive.isCompact
            ? compactColumns.clamp(1, 2)
            : maxColumns.clamp(1, responsive.isMedium ? 2 : 3);
        // A desktop window can contain a narrow shell pane or dialog. Use
        // the available form width to keep labels and picker affordances usable.
        final minFieldWidth = responsive.isExpanded ? 230.0 : 132.0;
        final availableColumns = ((width + gap) / (minFieldWidth + gap))
            .floor()
            .clamp(1, desiredColumns);
        final columns = largeText ? 1 : availableColumns;
        final columnWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: runGap,
          children: children.map((child) {
            final span = child is AppFormItem
                ? child.span.clamp(1, columns)
                : 1;
            return SizedBox(
              width: span == columns
                  ? width
                  : columnWidth * span + gap * (span - 1),
              child: child,
            );
          }).toList(),
        );
      },
    );
  }
}

enum AppFormSaveState { idle, dirty, saving, saved, failed, offlineDraft }

class AppFormActionBar extends StatelessWidget {
  const AppFormActionBar({
    super.key,
    required this.cancelLabel,
    required this.saveLabel,
    required this.onCancel,
    required this.onSave,
    this.draftLabel,
    this.continueLabel,
    this.submitLabel,
    this.onSaveDraft,
    this.onSaveAndContinue,
    this.onSubmit,
    this.state = AppFormSaveState.idle,
    this.statusLabel,
    this.stackOnCompact = false,
    this.compact = false,
    this.cancelVariant = AppButtonVariant.text,
    this.equalActionWidths = false,
    this.actionDirection,
  });
  final String cancelLabel;
  final String saveLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onSave;
  final String? draftLabel;
  final String? continueLabel;
  final String? submitLabel;
  final VoidCallback? onSaveDraft;
  final VoidCallback? onSaveAndContinue;
  final VoidCallback? onSubmit;
  final AppFormSaveState state;
  final String? statusLabel;
  final bool stackOnCompact;
  final bool compact;
  final AppButtonVariant cancelVariant;
  final bool equalActionWidths;
  final TextDirection? actionDirection;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final busy = state == AppFormSaveState.saving;
    final buttons = <Widget>[
      AppButton(
        label: cancelLabel,
        size: compact ? AppButtonSize.compact : AppButtonSize.normal,
        wrapLabel: compact,
        variant: cancelVariant,
        onPressed: busy ? null : onCancel,
      ),
      if (onSaveDraft != null && draftLabel != null)
        AppButton(
          label: draftLabel!,
          variant: AppButtonVariant.outline,
          onPressed: busy ? null : onSaveDraft,
        ),
      if (onSaveAndContinue != null && continueLabel != null)
        AppButton(
          label: continueLabel!,
          variant: AppButtonVariant.tonal,
          onPressed: busy ? null : onSaveAndContinue,
        ),
      AppButton(
        label: saveLabel,
        size: compact ? AppButtonSize.compact : AppButtonSize.normal,
        wrapLabel: compact,
        icon: Icons.save_outlined,
        loading: busy,
        onPressed: onSave,
      ),
      if (onSubmit != null && submitLabel != null)
        AppButton(
          label: submitLabel!,
          trailingIcon: Icons.arrow_forward,
          onPressed: busy ? null : onSubmit,
        ),
    ];
    // A pinned sheet already owns its padding and surface. Keep the primary
    // action broad and in a stable position instead of a second padded Wrap.
    if (compact && buttons.length == 2 && statusLabel == null) {
      return Row(
        textDirection: actionDirection,
        children: [
          Expanded(child: buttons.first),
          const SizedBox(width: AppSpacing.xs),
          Expanded(flex: equalActionWidths ? 1 : 2, child: buttons.last),
        ],
      );
    }
    if (stackOnCompact && MediaQuery.sizeOf(context).width < 600) {
      return Material(
        color: cs.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (statusLabel != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(statusLabel!),
                ),
              for (final button in buttons.reversed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: SizedBox(width: double.infinity, child: button),
                ),
            ],
          ),
        ),
      );
    }
    return Material(
      color: cs.surfaceContainerLow,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.xs : AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (statusLabel != null) ...[
              Icon(_statusIcon, size: 18, color: _statusColor(cs)),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  statusLabel!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ] else if (!compact)
              const Spacer(),
            Flexible(
              flex: 3,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: buttons,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData get _statusIcon => switch (state) {
    AppFormSaveState.saved => Icons.check_circle_outline,
    AppFormSaveState.failed => Icons.error_outline,
    AppFormSaveState.offlineDraft => Icons.cloud_off_outlined,
    AppFormSaveState.saving => Icons.sync,
    _ => Icons.edit_outlined,
  };

  Color _statusColor(ColorScheme cs) => switch (state) {
    AppFormSaveState.failed => cs.error,
    AppFormSaveState.saved => cs.tertiary,
    _ => cs.onSurfaceVariant,
  };
}

class AppValidationSummary extends StatelessWidget {
  const AppValidationSummary({
    super.key,
    required this.title,
    required this.errors,
  });
  final String title;
  final List<String> errors;

  @override
  Widget build(BuildContext context) {
    if (errors.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      label: '$title ${errors.join(', ')}',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: cs.onErrorContainer),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: cs.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ...errors.map(
                    (error) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                      child: Text(
                        '• $error',
                        style: TextStyle(color: cs.onErrorContainer),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
