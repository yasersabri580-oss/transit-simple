import 'package:flutter/material.dart';

/// Stable navigation identities. No finance operation or business rule here.
enum TransitTab { home, persons, waybills, incomingCargo, reports }

/// The five permanent destinations of Transit Simple on mobile.
/// Navigation is controlled by the host; no original Transity routes copied.
class TransitBottomNavigation extends StatelessWidget {
  const TransitBottomNavigation({
    super.key,
    required this.selectedTab,
    required this.onSelected,
  });

  final TransitTab selectedTab;
  final ValueChanged<TransitTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final ps = Localizations.maybeLocaleOf(context)?.languageCode == 'ps';
    final destinations = [
      (TransitTab.home, ps ? 'کور' : 'خانه', Icons.home_outlined, Icons.home_rounded),
      (TransitTab.persons, ps ? 'اشخاص' : 'اشخاص', Icons.people_outline_rounded, Icons.people_rounded),
      (TransitTab.waybills, ps ? 'بارنامې' : 'بارنامه‌ها', Icons.description_outlined, Icons.description_rounded),
      (TransitTab.incomingCargo, ps ? 'راتلونکي بارونه' : 'بارهای ورودی', Icons.move_to_inbox_outlined, Icons.move_to_inbox_rounded),
      (TransitTab.reports, ps ? 'راپورونه' : 'گزارش‌ها', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
    ];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: colors.surface,
        child: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (tab, label, icon, activeIcon) in destinations)
                      Expanded(
                        child: Semantics(
                          selected: selectedTab == tab,
                          button: true,
                          label: label,
                          onTap: () => onSelected(tab),
                          excludeSemantics: true,
                          child: InkWell(
                            key: ValueKey(tab),
                            onTap: () => onSelected(tab),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 60),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      constraints: const BoxConstraints(minWidth: 42, minHeight: 30),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: selectedTab == tab
                                            ? colors.secondaryContainer
                                            : Colors.transparent,
                                      ),
                                      child: Icon(
                                        selectedTab == tab ? activeIcon : icon,
                                        size: 23,
                                        color: selectedTab == tab
                                            ? colors.onSecondaryContainer
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: selectedTab == tab
                                            ? colors.onSurface
                                            : colors.onSurfaceVariant,
                                        fontWeight: selectedTab == tab
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
