import 'package:flutter/material.dart';

import '../app_tokens.dart';
import '../primitives/app_button.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) => _AppStateLayout(
    icon: icon,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    secondaryActionLabel: secondaryActionLabel,
    onSecondaryAction: onSecondaryAction,
  );
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.title,
    required this.retryLabel,
    this.message,
    this.onRetry,
  });
  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _AppStateLayout(
    icon: Icons.error_outline,
    title: title,
    message: message,
    tone: _StateTone.error,
    actionLabel: retryLabel,
    onAction: onRetry,
  );
}

class AppOfflineState extends StatelessWidget {
  const AppOfflineState({
    super.key,
    required this.title,
    this.message,
    this.retryLabel,
    this.onRetry,
    this.hasCachedContent = false,
  });
  final String title;
  final String? message;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final bool hasCachedContent;

  @override
  Widget build(BuildContext context) {
    if (hasCachedContent) {
      final cs = Theme.of(context).colorScheme;
      return MaterialBanner(
        backgroundColor: cs.secondaryContainer,
        leading: Icon(Icons.cloud_off_outlined, color: cs.onSecondaryContainer),
        content: Text(
          message ?? title,
          style: TextStyle(color: cs.onSecondaryContainer),
        ),
        actions: [
          if (onRetry != null && retryLabel != null)
            TextButton(onPressed: onRetry, child: Text(retryLabel!)),
        ],
      );
    }
    return _AppStateLayout(
      icon: Icons.cloud_off_outlined,
      title: title,
      message: message,
      tone: _StateTone.warning,
      actionLabel: retryLabel,
      onAction: onRetry,
    );
  }
}

class AppOfflineIndicator extends StatelessWidget {
  const AppOfflineIndicator({
    super.key,
    required this.label,
    this.actionLabel,
    this.onAction,
  });

  final String label;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      label: label,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        color: cs.secondaryContainer,
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 18,
              color: cs.onSecondaryContainer,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: cs.onSecondaryContainer),
              ),
            ),
            if (actionLabel != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}

class AppPermissionState extends StatelessWidget {
  const AppPermissionState({
    super.key,
    required this.title,
    required this.actionLabel,
    this.message,
    this.onAction,
  });
  final String title;
  final String? message;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _AppStateLayout(
    icon: Icons.lock_outline,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

enum _StateTone { neutral, warning, error }

class _AppStateLayout extends StatelessWidget {
  const _AppStateLayout({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.tone = _StateTone.neutral,
  });
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final _StateTone tone;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = switch (tone) {
      _StateTone.error => cs.error,
      _StateTone.warning => cs.secondary,
      _ => cs.primary,
    };
    return Semantics(
      liveRegion: tone == _StateTone.error,
      label: '$title${message == null ? '' : '. $message'}',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.appOpacity(.12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 34, color: color),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
                if (actionLabel != null || secondaryActionLabel != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (secondaryActionLabel != null)
                        AppButton(
                          label: secondaryActionLabel!,
                          variant: AppButtonVariant.text,
                          onPressed: onSecondaryAction,
                        ),
                      if (actionLabel != null)
                        AppButton(label: actionLabel!, onPressed: onAction),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
