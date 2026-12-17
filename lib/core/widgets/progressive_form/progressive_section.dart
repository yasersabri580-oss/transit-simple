import 'package:flutter/material.dart';
import '../app_tokens.dart';

/// Controlled optional section. Children stay mounted so draft input and focus
/// handles survive closing. The owning form reveals it before focusing errors.
class ProgressiveSection extends StatelessWidget {
  const ProgressiveSection({
    super.key,
    required this.title,
    required this.expanded,
    required this.onChanged,
    required this.child,
    this.summary,
    this.outlined = true,
    this.compact = false,
    this.icon,
  });
  final String title;
  final String? summary;
  final bool outlined;
  final bool compact;
  final IconData? icon;
  final bool expanded;
  final ValueChanged<bool> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: expanded,
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: AppDesignTheme.of(context).controlRadius,
              side: outlined
                  ? BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    )
                  : BorderSide.none,
            ),
            child: ListTile(
              dense: compact,
              minTileHeight: compact
                  ? AppDesignTheme.of(context).config.controlHeight
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
              ),
              minVerticalPadding: AppSpacing.xs,
              leading: icon == null
                  ? null
                  : Icon(icon, color: Theme.of(context).colorScheme.primary),
              title: Text(title, style: Theme.of(context).textTheme.titleSmall),
              subtitle: summary == null
                  ? null
                  : Text(
                      summary!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
              trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
              onTap: () => onChanged(!expanded),
            ),
          ),
        ),
        AnimatedSize(
          duration: AppDesignTheme.of(context).motion(context, 180),
          alignment: AlignmentDirectional.topStart,
          child: Offstage(
            offstage: !expanded,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: child,
            ),
          ),
        ),
      ],
    ),
  );
}
