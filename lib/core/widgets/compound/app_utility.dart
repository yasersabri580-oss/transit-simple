import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_tokens.dart';
import '../primitives/app_indicators.dart';

class AppLabelValue extends StatelessWidget {
  const AppLabelValue({
    super.key,
    required this.label,
    this.value,
    this.emptyValue = '—',
    this.icon,
    this.selectable = false,
    this.trailing,
    this.compact = false,
    this.labelMaxLines,
    this.valueTextAlign,
    this.labelStyle,
    this.valueStyle,
  });
  final String label;
  final String? value;
  final String emptyValue;
  final IconData? icon;
  final bool selectable;
  final Widget? trailing;
  final bool compact;
  final int? labelMaxLines;
  final TextAlign? valueTextAlign;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final display = value == null || value!.trim().isEmpty
        ? emptyValue
        : value!;
    final valueWidget = selectable
        ? SelectableText(
            display,
            style: valueStyle ?? Theme.of(context).textTheme.bodyMedium,
            textAlign: valueTextAlign,
          )
        : Text(
            display,
            style: valueStyle ?? Theme.of(context).textTheme.bodyMedium,
            textAlign: valueTextAlign,
          );
    final labelWidget = Text(
      label,
      maxLines: compact ? (labelMaxLines ?? 1) : null,
      overflow: compact ? TextOverflow.ellipsis : null,
      style:
          labelStyle ??
          Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
    );
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: compact ? AppSpacing.xxs : AppSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: cs.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(
            child: compact
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: labelWidget),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(flex: 3, child: valueWidget),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      labelWidget,
                      const SizedBox(height: AppSpacing.xxs),
                      valueWidget,
                    ],
                  ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class AppCopyableValue extends StatelessWidget {
  const AppCopyableValue({
    super.key,
    required this.label,
    required this.value,
    required this.copyTooltip,
    this.icon,
    this.onCopied,
    this.compact = false,
  });
  final String label;
  final String value;
  final String copyTooltip;
  final IconData? icon;
  final ValueChanged<String>? onCopied;
  final bool compact;

  @override
  Widget build(BuildContext context) => AppLabelValue(
    label: label,
    value: value,
    icon: icon,
    selectable: true,
    compact: compact,
    trailing: IconButton(
      tooltip: copyTooltip,
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        onCopied?.call(value);
      },
      constraints: compact
          ? const BoxConstraints.tightFor(
              width: AppTouchTarget.minimum,
              height: AppTouchTarget.minimum,
            )
          : null,
      icon: const Icon(Icons.copy_outlined, size: 19),
    ),
  );
}

enum AppSyncStatus { synced, pending, syncing, failed, conflict, offline }

class AppSyncStatusIndicator extends StatelessWidget {
  const AppSyncStatusIndicator({
    super.key,
    required this.status,
    required this.label,
    this.compact = false,
  });
  final AppSyncStatus status;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      AppSyncStatus.synced => (
        AppStatusTone.success,
        Icons.cloud_done_outlined,
      ),
      AppSyncStatus.pending => (AppStatusTone.warning, Icons.schedule_outlined),
      AppSyncStatus.syncing => (AppStatusTone.info, Icons.sync),
      AppSyncStatus.failed => (
        AppStatusTone.danger,
        Icons.sync_problem_outlined,
      ),
      AppSyncStatus.conflict => (
        AppStatusTone.danger,
        Icons.call_split_outlined,
      ),
      AppSyncStatus.offline => (
        AppStatusTone.neutral,
        Icons.cloud_off_outlined,
      ),
    };
    return AppStatusBadge(label: label, tone: tone, icon: icon);
  }
}
