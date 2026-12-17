import 'package:flutter/material.dart';
import '../app_tokens.dart';
import '../primitives/app_button.dart';

/// Presentation contract for a business issue. Record IDs, reason, routing,
/// permissions and revalidation belong to the feature's coordinator.
class ActionableFeedback extends StatelessWidget {
  const ActionableFeedback({
    super.key,
    required this.title,
    required this.explanation,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });
  final String title, explanation, actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: cs.onSecondaryContainer),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(explanation, style: TextStyle(color: cs.onSecondaryContainer)),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                AppButton(
                  label: actionLabel,
                  wrapLabel: true,
                  onPressed: onAction,
                ),
                if (secondaryLabel != null)
                  TextButtonTheme(
                    data: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: cs.onSecondaryContainer,
                      ),
                    ),
                    child: AppButton(
                      label: secondaryLabel!,
                      wrapLabel: true,
                      variant: AppButtonVariant.text,
                      onPressed: onSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
