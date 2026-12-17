import 'package:flutter/material.dart';
import '../widgets/nova_bottom_navigation_bar.dart';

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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: NovaBottomNavigationBar(
        labels: [for (final destination in destinations) destination.$2],
        icons: [for (final destination in destinations) destination.$3],
        selectedIndex: selectedTab.index,
        onTabItemSelected: (index) => onSelected(destinations[index].$1),
      ),
    );
  }
}
