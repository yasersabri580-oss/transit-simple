import 'package:flutter/material.dart';

import 'transit_bottom_navigation.dart';

/// Mobile-only shell. The host supplies real pages and controls tab changes.
/// All five pages retain their widget state while switching destinations.
class TransitMobileShell extends StatelessWidget {
  const TransitMobileShell({
    super.key,
    required this.selectedTab,
    required this.onSelected,
    required this.home,
    required this.persons,
    required this.waybills,
    required this.incomingCargo,
    required this.reports,
    this.appBar,
    this.drawer,
  });

  final TransitTab selectedTab;
  final ValueChanged<TransitTab> onSelected;
  final Widget home, persons, waybills, incomingCargo, reports;
  final PreferredSizeWidget? appBar;
  final Widget? drawer;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: appBar,
      drawer: drawer,
      body: IndexedStack(
        index: selectedTab.index,
        children: [home, persons, waybills, incomingCargo, reports],
      ),
      bottomNavigationBar: TransitBottomNavigation(
        selectedTab: selectedTab,
        onSelected: onSelected,
      ),
    ),
  );
}
