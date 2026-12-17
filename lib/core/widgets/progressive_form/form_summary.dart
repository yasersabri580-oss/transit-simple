import 'package:flutter/material.dart';
import '../app_tokens.dart';

/// A compact, explicit edit affordance for a form's secondary information.
/// The form owns the value, editor, validation and persistence.
class AppFormSummary extends StatelessWidget {
  const AppFormSummary({
    super.key,
    required this.label,
    required this.value,
    required this.editLabel,
    required this.onEdit,
    this.errorText,
    this.inline = false,
  });

  final String label, value, editLabel;
  final VoidCallback? onEdit;
  final String? errorText;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final caption = Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
    );
    final content = Text(
      value,
      style: inline ? theme.textTheme.titleSmall : theme.textTheme.titleMedium,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: inline ? Colors.transparent : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: inline ? 0 : AppSpacing.sm,
              end: inline ? 0 : AppSpacing.xxs,
              top: inline ? 0 : AppSpacing.xxs,
              bottom: inline ? 0 : AppSpacing.xxs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: inline
                      ? Wrap(
                          spacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [caption, content],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [caption, content],
                        ),
                ),
                const SizedBox(width: AppSpacing.xs),
                TextButton.icon(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(
                    editLabel,
                    style: TextStyle(
                      fontFamily: theme.textTheme.labelLarge?.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ),
      ],
    );
  }
}
