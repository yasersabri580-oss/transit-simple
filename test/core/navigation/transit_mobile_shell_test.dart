import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/navigation/transit_bottom_navigation.dart';
import '../../../lib/core/navigation/transit_mobile_shell.dart';

void main() {
  testWidgets('five RTL destinations open their corresponding real-page slots',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var current = TransitTab.home;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(builder: (context, setState) {
        return TransitMobileShell(
          selectedTab: current,
          onSelected: (tab) => setState(() => current = tab),
          home: const Text('home-body'),
          persons: const Text('persons-body'),
          waybills: const Text('waybills-body'),
          incomingCargo: const Text('incoming-body'),
          reports: const Text('reports-body'),
        );
      }),
    ));
    for (final label in ['خانه', 'اشخاص', 'بارنامه‌ها', 'بارهای ورودی', 'گزارش‌ها']) {
      expect(find.text(label), findsOneWidget);
    }
    for (final label in ['دریافت', 'پرداخت', 'بیشتر']) {
      expect(find.text(label), findsNothing);
    }
    expect(tester.getCenter(find.byKey(const ValueKey(TransitTab.home))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey(TransitTab.reports))).dx));
    const bodies = ['home-body', 'persons-body', 'waybills-body', 'incoming-body', 'reports-body'];
    for (final tab in TransitTab.values) {
      await tester.tap(find.byKey(ValueKey(tab)));
      await tester.pumpAndSettle();
      expect(current, tab);
      expect(find.text(bodies[tab.index]).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
