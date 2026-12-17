import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/modules/parties/presentation/pages/parties_page.dart';
import '../../../lib/modules/parties/presentation/pages/person_details_page.dart';
import '../../../lib/modules/parties/presentation/person_view_data.dart';
import '../../../lib/modules/local_finance/presentation/cash_journal_card.dart';

void main() {
  const person = PersonViewData(id: 1, name: 'احمد', code: 'P 123',
    phone: '0700000000', balance: '5,000', status: PersonBalanceStatus.debtor);
  testWidgets('list currency chips replace roles; card opens only dossier', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var query = const PersonsQuery();
    PersonViewData? opened;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (context, setState) => PartiesPage(query: query, rows: const [person],
        total: 1, onQueryChanged: (q) => setState(() => query = q),
        onAdd: () {}, onOpenPerson: (p) => opened = p),
    ))));
    for (final label in ['افغانی', 'دالر', 'تومان', 'یورو', 'احمد']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byIcon(Icons.phone), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
    expect(find.text('مشتری'), findsNothing);
    await tester.tap(find.text('دالر')); await tester.pumpAndSettle();
    expect(query.currency, PersonCurrency.usd);
    await tester.tap(find.text('احمد'));
    expect(opened, person);
    expect(tester.takeException(), isNull);
  });
  testWidgets('dossier uses shared journal card and only receive/payment', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    PersonTransactionKind? kind;
    PersonTransactionViewData? opened;
    const record = PersonTransactionViewData(id: 2, kind: PersonTransactionKind.payment,
      title: 'ثبت آزمایشی', amount: '5,000', date: '2026-12-17');
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PersonDetailsPage(
      person: person, query: const PersonHistoryQuery(), received: '0', paid: '5,000',
      rows: const [record], total: 1, onQueryChanged: (_) {}, onBack: () {},
      onTransaction: (v) => kind = v, onOpenTransaction: (v) => opened = v,
      onStatement: () {}, onEdit: () {}, onDelete: () {},
    ))));
    expect(find.byType(CashJournalCard), findsOneWidget);
    expect(find.text('گردش کامل'), findsNothing);
    expect(find.text('نقدی'), findsNothing);
    expect(find.text('گزارش‌ها'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'دریافت'));
    expect(kind, PersonTransactionKind.receive);
    await tester.tap(find.text('ثبت آزمایشی'));
    expect(opened, record);
    expect(tester.takeException(), isNull);
  });
}
