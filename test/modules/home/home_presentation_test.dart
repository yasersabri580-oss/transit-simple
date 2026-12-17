import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/modules/home/presentation/pages/home.dart';
import '../../../lib/modules/local_finance/presentation/cash_journal_card.dart';

void main() {
  testWidgets('mobile home has only four totals and five actions; delegates taps', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    HomeAction? action;
    HomeJournalEntry? opened;
    const item = HomeJournalEntry(id: '1:AFN', kind: FinanceVisualKind.receive,
      title: 'احمد', amount: '5,000', date: '2026-12-17');
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Home(
      totals: const HomeTotals(received: '5,000', paid: '2,000',
        expenses: '500', income: '1,000'), recent: const [item],
      onAction: (value) => action = value, onOpenEntry: (value) => opened = value,
    ))));
    for (final label in ['مجموع دریافت‌ها', 'مجموع پرداخت‌ها', 'مجموع مصارف', 'مجموع عواید',
      'عملیات سریع', 'ثبت بارنامه', 'آخرین عملیات']) {
      expect(find.text(label), findsOneWidget);
    }
    for (final label in ['ثبت سفر', 'نمای کلی عملیات', 'کارهای باقی مانده']) {
      expect(find.text(label), findsNothing);
    }
    await tester.tap(find.text('ثبت بارنامه'));
    expect(action, HomeAction.waybill);
    await tester.tap(find.text('احمد'));
    expect(opened, item);
    expect(tester.takeException(), isNull);
  });

  test('protected operation colors match original', () {
    expect(FinanceCardStyle.identity(FinanceVisualKind.receive).$1, const Color(0xffb81325));
    expect(FinanceCardStyle.identity(FinanceVisualKind.payment).$1, const Color(0xff08784d));
    expect(FinanceCardStyle.identity(FinanceVisualKind.expense).$1, const Color(0xff8a6800));
    expect(FinanceCardStyle.identity(FinanceVisualKind.income).$1, const Color(0xff086bc9));
  });
}
