import 'package:flutter/material.dart';

import '../../../local_finance/presentation/cash_journal_card.dart';

enum HomeAction { income, waybill, receive, payment, expense }

/// Read model for the four summary cards, already formatted for ONE currency
/// and the chosen period by Transit Simple's canonical selectors.
class HomeTotals {
  const HomeTotals({required this.received, required this.paid,
    required this.expenses, required this.income});
  final String received, paid, expenses, income;
}

/// A journal row from Transit Simple, not a copied Transity domain entity.
class HomeJournalEntry {
  const HomeJournalEntry({required this.id, required this.kind,
    required this.title, required this.amount, required this.date,
    this.description, this.creator});
  final Object id;
  final FinanceVisualKind kind;
  final String title, amount, date;
  final String? description, creator;
}

/// Mobile dashboard visual port of CompanyCashJournal from original Transity.
/// The host owns localization preferences, querying, filtering, navigation,
/// editing, persistence and all transaction calculations. No sample data.
class Home extends StatelessWidget {
  const Home({super.key, required this.totals, required this.recent,
    required this.onAction, required this.onOpenEntry,
    this.onSelectSummary, this.selectedSummary, this.onRefresh});
  final HomeTotals totals;
  /// Already sorted newest first and scoped by the host.
  final List<HomeJournalEntry> recent;
  final ValueChanged<HomeAction> onAction;
  final ValueChanged<HomeJournalEntry> onOpenEntry;
  final ValueChanged<FinanceVisualKind>? onSelectSummary;
  final FinanceVisualKind? selectedSummary;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final ps = Localizations.maybeLocaleOf(context)?.languageCode == 'ps';
    String t(String fa, String pashto) => ps ? pashto : fa;
    String operation(FinanceVisualKind kind) => switch (kind) {
      FinanceVisualKind.receive => t('دریافت', 'ترلاسه کول'),
      FinanceVisualKind.payment => t('پرداخت', 'ورکړه'),
      FinanceVisualKind.expense => t('مصرف', 'لګښت'),
      FinanceVisualKind.income => t('عاید', 'عاید'),
      FinanceVisualKind.addition => t('افزودن پول', 'پیسې زیاتول'),
    };
    final metrics = [
      (FinanceVisualKind.receive, t('مجموع دریافت‌ها', 'ټولې ترلاسه شوې پیسې'), totals.received),
      (FinanceVisualKind.payment, t('مجموع پرداخت‌ها', 'ټولې ورکړې'), totals.paid),
      (FinanceVisualKind.expense, t('مجموع مصارف', 'ټول لګښتونه'), totals.expenses),
      (FinanceVisualKind.income, t('مجموع عواید', 'ټول عواید'), totals.income),
    ];
    final actions = [
      (HomeAction.income, operation(FinanceVisualKind.income), FinanceVisualKind.income, Icons.trending_up_rounded),
      (HomeAction.waybill, t('ثبت بارنامه', 'بارنامه ثبتول'), null, Icons.inventory_2_outlined),
      (HomeAction.receive, operation(FinanceVisualKind.receive), FinanceVisualKind.receive, Icons.north_east_rounded),
      (HomeAction.payment, operation(FinanceVisualKind.payment), FinanceVisualKind.payment, Icons.south_rounded),
      (HomeAction.expense, operation(FinanceVisualKind.expense), FinanceVisualKind.expense, Icons.receipt_long_outlined),
    ];
    final theme = Theme.of(context);
    Widget heading(String label, IconData icon) => Row(children: [
      Icon(icon, color: theme.colorScheme.primary, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
    ]);
    final list = ListView(
      key: const PageStorageKey('simple-home'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      children: [
        LayoutBuilder(builder: (context, bounds) {
          // Two columns fit four totals without shrinking values to unreadable
          // widths; large text falls back to one column.
          final columns = bounds.maxWidth >= 240 * MediaQuery.textScalerOf(context).scale(1) ? 2 : 1;
          final width = (bounds.maxWidth - 8 * (columns - 1)) / columns;
          return Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (kind, label, amount) in metrics)
              SizedBox(width: width, child: FinanceSurface(
                selected: selectedSummary == kind,
                onTap: onSelectSummary == null ? null : () => onSelectSummary!(kind),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(FinanceCardStyle.identity(kind).$2,
                      color: FinanceCardStyle.accent(context, kind), size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(label, maxLines: 2,
                      style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: FittedBox(
                    fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                    child: Text(amount, style: theme.textTheme.titleMedium?.copyWith(
                      color: FinanceCardStyle.readable(context, FinanceCardStyle.accent(context, kind),
                        selectedSummary == kind ? theme.colorScheme.primaryContainer :
                          theme.brightness == Brightness.dark ? theme.colorScheme.surfaceContainerLow : Colors.white),
                      fontWeight: FontWeight.w800)),
                  )),
                ]),
              )),
          ]);
        }),
        const SizedBox(height: 12),
        FinanceSurface(padding: const EdgeInsets.all(12), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(t('عملیات سریع', 'چټک عملیات'), Icons.bolt_outlined),
            const SizedBox(height: 8),
            LayoutBuilder(builder: (context, bounds) {
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final columns = bounds.maxWidth >= 320 * scale ? 5 :
                bounds.maxWidth >= 210 * scale ? 3 : 2;
              final width = (bounds.maxWidth - 8 * (columns - 1)) / columns;
              return Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (action, label, kind, icon) in actions)
                  SizedBox(width: width, child: FinanceSurface(
                    onTap: () => onAction(action),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(icon, color: kind == null ? theme.colorScheme.primary :
                          FinanceCardStyle.accent(context, kind), size: 24),
                        const SizedBox(height: 4),
                        Text(label, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
                      ])),
                  )),
              ]);
            }),
          ],
        )),
        const SizedBox(height: 12),
        FinanceSurface(padding: const EdgeInsets.all(12), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(t('آخرین عملیات', 'وروستي عملیات'), Icons.receipt_long_outlined),
            const SizedBox(height: 8),
            if (recent.isEmpty)
              Padding(padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(t('هنوز عملیاتی ثبت نشده است', 'تر اوسه عملیات نه دي ثبت شوي'),
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall))
            else
              for (final entry in recent.take(6)) ...[
                CashJournalCard(key: ValueKey(entry.id), kind: entry.kind,
                  title: entry.title, amount: entry.amount, date: entry.date,
                  operationLabel: operation(entry.kind), description: entry.description,
                  creator: entry.creator, onTap: () => onOpenEntry(entry)),
                const SizedBox(height: 8),
              ],
          ],
        )),
      ],
    );
    return Directionality(textDirection: TextDirection.rtl,
      child: onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list));
  }
}
