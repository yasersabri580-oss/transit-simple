import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:transit/core/widgets/app_tokens.dart';

/// A tab item descriptor for [NovaBottomNavigationBar].
class NovaTabItem {
  const NovaTabItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// RTL-aware bottom navigation bar with smooth sliding indicator animation.
///
/// Drop-in replacement for `motion_tab_bar_v2`'s `MotionTabBar` that
/// correctly supports right-to-left layouts by reading the ambient
/// [TextDirection] from [Directionality].
///
/// Example usage:
/// ```dart
/// NovaBottomNavigationBar(
///   labels: ['Home', 'Search', 'Profile'],
///   icons: [Icons.home, Icons.search, Icons.person],
///   initialSelectedTab: 'Home',
///   onTabItemSelected: (index) => setState(() => _tab = index),
/// )
/// ```
class NovaBottomNavigationBar extends StatefulWidget {
  const NovaBottomNavigationBar({
    super.key,
    required this.labels,
    required this.icons,
    required this.onTabItemSelected,
    this.initialSelectedTab,
    this.enabled,
    this.actionIndex,
    this.onAction,
    this.selectedIndex,
    this.tabBarHeight = 64.0,
    this.tabSize = 48.0,
    this.backgroundColor,
    this.tabIconColor,
    this.tabSelectedColor,
    this.textStyle,
    this.indicatorHeight = 0.0,
    this.animationDuration = const Duration(milliseconds: 200),
    this.animationCurve = Curves.easeOutCubic,
  }) : assert(
         labels.length == icons.length,
         'labels and icons must have the same length.',
       );

  /// Tab labels, one per tab.
  final List<String> labels;
  final List<bool>? enabled;

  /// An action never changes the selected destination.
  final int? actionIndex;
  final VoidCallback? onAction;

  /// Tab icons, one per tab.  Must match [labels] in length.
  final List<IconData> icons;

  /// Called with the zero-based index of the newly selected tab.
  final ValueChanged<int> onTabItemSelected;

  /// Label string of the tab that should be selected on first build.
  /// Ignored when [selectedIndex] is provided.
  final String? initialSelectedTab;

  /// Controlled selected index.  When non-null, this overrides any internal
  /// selection state and [initialSelectedTab]. Use -1 for a secondary drawer
  /// destination that is not represented by a bottom tab.
  final int? selectedIndex;

  /// Minimum content height, excluding system safe-area insets.
  /// Grows naturally for larger text or wrapped labels.
  final double tabBarHeight;

  /// Legacy size token: the displayed icon is half this value.
  final double tabSize;

  /// Bar background color.  Defaults to [ColorScheme.surface].
  final Color? backgroundColor;

  /// Icon color for unselected tabs.  Defaults to [ColorScheme.onSurfaceVariant].
  final Color? tabIconColor;

  /// Icon and label color for the selected tab.  Defaults to [ColorScheme.primary].
  final Color? tabSelectedColor;

  /// Text style applied to tab labels.
  final TextStyle? textStyle;

  /// Optional legacy underline. Off by default; the pill marks selection.
  final double indicatorHeight;

  /// Duration of the slide and icon animations.
  final Duration animationDuration;

  /// Easing curve applied to the slide and icon animations.
  final Curve animationCurve;

  @override
  State<NovaBottomNavigationBar> createState() =>
      _NovaBottomNavigationBarState();
}

class _NovaBottomNavigationBarState extends State<NovaBottomNavigationBar> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _resolveInitialIndex();
  }

  @override
  void didUpdateWidget(NovaBottomNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != null &&
        widget.selectedIndex != _selectedIndex) {
      setState(() => _selectedIndex = widget.selectedIndex!);
    }
  }

  int _resolveInitialIndex() {
    if (widget.selectedIndex != null) return widget.selectedIndex!;
    if (widget.initialSelectedTab != null) {
      final idx = widget.labels.indexOf(widget.initialSelectedTab!);
      return idx >= 0 ? idx : 0;
    }
    return 0;
  }

  void _handleTap(int index) {
    if (widget.enabled?[index] == false) return;
    if (index == widget.actionIndex) {
      widget.onAction?.call();
      return;
    }
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    widget.onTabItemSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final bgColor = widget.backgroundColor ?? colorScheme.surface;
    final selectedColor = widget.tabSelectedColor ?? colorScheme.primary;
    final unselectedColor = widget.tabIconColor ?? colorScheme.onSurfaceVariant;
    final count = widget.labels.length;

    if (count == 0) return const SizedBox.shrink();

    final topSpacing = widget.tabBarHeight < 64
        ? AppSpacing.xxs
        : AppSpacing.xs;
    final iconSlotHeight = math.max(AppSpacing.xl, widget.tabSize * 0.5);
    final labelStyle =
        (widget.textStyle ?? Theme.of(context).textTheme.labelSmall ??
                const TextStyle())
            .copyWith(
              fontSize: widget.textStyle?.fontSize ?? 12,
              height: 1.2,
            );

    return Material(
      color: bgColor,
      child: DecoratedBox(
        key: const ValueKey('nova-navigation-surface'),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            // A small breathing space remains even when Android hides its
            // own navigation controls and reports a zero bottom inset.
            padding: EdgeInsets.only(
              bottom: AppSpacing.xxs + widget.indicatorHeight,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tabWidth = constraints.maxWidth / count;
                final indicatorLeft = isRtl
                    ? (count - 1 - _selectedIndex) * tabWidth
                    : _selectedIndex * tabWidth;
                final pillWidth = math.min(
                  AppTouchTarget.preferred,
                  tabWidth * 0.76,
                );
                final hasSelection =
                    _selectedIndex >= 0 &&
                    _selectedIndex < count &&
                    widget.enabled?[_selectedIndex] != false &&
                    _selectedIndex != widget.actionIndex;

                return Stack(
                  children: [
                    if (hasSelection)
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: indicatorLeft),
                        duration: widget.animationDuration,
                        curve: widget.animationCurve,
                        builder: (context, leftPos, _) => Positioned(
                          left: leftPos + (tabWidth - pillWidth) / 2,
                          top: topSpacing,
                          width: pillWidth,
                          height: iconSlotHeight,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              key: const ValueKey('nova-navigation-selection'),
                              decoration: BoxDecoration(
                                color: selectedColor.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(
                                  iconSlotHeight / 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (hasSelection && widget.indicatorHeight > 0)
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: indicatorLeft),
                        duration: widget.animationDuration,
                        curve: widget.animationCurve,
                        builder: (context, leftPos, _) => Positioned(
                          left: leftPos,
                          bottom: 0,
                          width: tabWidth,
                          height: widget.indicatorHeight,
                          child: IgnorePointer(
                            child: ColoredBox(color: selectedColor),
                          ),
                        ),
                      ),
                    // Five equally wide, full-height hit targets. Let text
                    // determine the height instead of clipping at a fixed
                    // scaled height. All icons share the same top alignment.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          AppTouchTarget.preferred,
                          widget.tabBarHeight - AppSpacing.xxs,
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: List.generate(count, (index) {
                            final isAction = index == widget.actionIndex;
                            final enabled = widget.enabled?[index] != false;
                            return Expanded(
                              child: _NovaTabItem(
                                icon: isAction
                                    ? Icons.add_rounded
                                    : widget.icons[index],
                                label: widget.labels[index],
                                isSelected: hasSelection &&
                                    index == _selectedIndex,
                                isAction: isAction,
                                enabled: enabled,
                                selectedColor: selectedColor,
                                unselectedColor: unselectedColor,
                                actionIconColor: colorScheme.onPrimary,
                                textStyle: labelStyle,
                                iconSize: widget.tabSize * 0.5,
                                iconSlotHeight: iconSlotHeight,
                                topSpacing: topSpacing,
                                onTap: !enabled
                                    ? null
                                    : isAction
                                        ? widget.onAction
                                        : () => _handleTap(index),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ── Private tab item ────────────────────────────────────────────────────────

class _NovaTabItem extends StatelessWidget {
  const _NovaTabItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isAction,
    required this.enabled,
    required this.selectedColor,
    required this.unselectedColor,
    required this.actionIconColor,
    required this.iconSize,
    required this.iconSlotHeight,
    required this.topSpacing,
    required this.onTap,
    required this.textStyle,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isAction;
  final bool enabled;
  final Color selectedColor;
  final Color unselectedColor;
  final Color actionIconColor;
  final double iconSize;
  final double iconSlotHeight;
  final double topSpacing;
  final VoidCallback? onTap;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final active = isSelected || isAction;
    final baseColor = active ? selectedColor : unselectedColor;
    final color = enabled ? baseColor : baseColor.withValues(alpha: 0.38);
    final effectiveTextStyle = textStyle.copyWith(
      color: color,
      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
    );

    return Semantics(
      button: true,
      selected: isAction ? null : isSelected,
      enabled: enabled && onTap != null,
      child: InkWell(
        key: isAction ? const ValueKey('navigation-operation') : null,
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Padding(
          padding: EdgeInsets.only(
            top: topSpacing,
            left: AppSpacing.xxs / 2,
            right: AppSpacing.xxs / 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: iconSlotHeight,
                child: Center(
                  child: isAction
                      ? Container(
                          width: AppSpacing.xl,
                          height: AppSpacing.xl,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            color: actionIconColor,
                            size: iconSize,
                          ),
                        )
                      : Icon(icon, size: iconSize, color: color),
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                style: effectiveTextStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
