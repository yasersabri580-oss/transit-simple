import 'package:flutter/material.dart';

enum AppStatusTone { neutral, info, success, warning, danger }

({Color foreground, Color background}) _toneColors(
  ColorScheme cs,
  AppStatusTone tone,
) {
  return switch (tone) {
    AppStatusTone.neutral => (
      foreground: cs.onSurfaceVariant,
      background: cs.surfaceContainerHighest,
    ),
    AppStatusTone.info => (
      foreground: cs.onPrimaryContainer,
      background: cs.primaryContainer,
    ),
    AppStatusTone.success => (
      foreground: cs.onTertiaryContainer,
      background: cs.tertiaryContainer,
    ),
    AppStatusTone.warning => (
      foreground: cs.onSecondaryContainer,
      background: cs.secondaryContainer,
    ),
    AppStatusTone.danger => (
      foreground: cs.onErrorContainer,
      background: cs.errorContainer,
    ),
  };
}

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.tone = AppStatusTone.neutral,
    this.icon,
    this.accent,
  });
  final String label;
  final AppStatusTone tone;
  final IconData? icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final custom = accent;
    final colors = custom == null ? _toneColors(Theme.of(context).colorScheme, tone) :
        (foreground: custom.computeLuminance() > 0.179 ? Colors.black : Colors.white, background: custom);
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? Icons.circle,
              size: icon == null ? 8 : 15,
              color: colors.foreground,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.enabled = true,
    this.dense = false,
  });
  final String label;
  final IconData? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final bool enabled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final chip = FilterChip(
      label: Text(label),
      labelStyle: dense ? Theme.of(context).textTheme.labelMedium : null,
      labelPadding: dense ? const EdgeInsets.symmetric(horizontal: 2) : null,
      padding: dense ? const EdgeInsets.symmetric(horizontal: 4) : null,
      visualDensity: dense ? VisualDensity.compact : null,
      avatar: icon == null ? null : Icon(icon, size: 17),
      selected: selected,
      onSelected: enabled ? onSelected : null,
      onDeleted: enabled ? onDeleted : null,
      showCheckmark: true,
    );
    return dense
        ? ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: chip,
          )
        : chip;
  }
}

enum AppAvatarSize { small, medium, large }

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.image,
    this.initials,
    this.fallbackIcon = Icons.person_outline,
    this.size = AppAvatarSize.medium,
    this.semanticLabel,
    this.backgroundColor,
    this.foregroundColor,
  });
  final ImageProvider? image;
  final String? initials;
  final IconData fallbackIcon;
  final AppAvatarSize size;
  final String? semanticLabel;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final diameter = switch (size) {
      AppAvatarSize.small => 32.0,
      AppAvatarSize.medium => 44.0,
      AppAvatarSize.large => 64.0,
    };
    final cs = Theme.of(context).colorScheme;
    final cleanInitials = initials?.trim();
    return Semantics(
      image: image != null,
      label: semanticLabel,
      child: CircleAvatar(
        radius: diameter / 2,
        backgroundColor: backgroundColor ?? cs.primaryContainer,
        foregroundImage: image,
        foregroundColor: foregroundColor ?? cs.onPrimaryContainer,
        child: cleanInitials != null && cleanInitials.isNotEmpty
            ? Text(
                cleanInitials,
                style: TextStyle(
                  fontSize: diameter * .32,
                  fontWeight: FontWeight.w700,
                ),
              )
            : Icon(fallbackIcon, size: diameter * .48),
      ),
    );
  }
}
