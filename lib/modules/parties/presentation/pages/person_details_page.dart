import 'package:flutter/material.dart';
import '../../../../core/widgets/compact_list_controls.dart';
import '../../../local_finance/presentation/cash_journal_card.dart';
import '../person_view_data.dart';

/// Single dossier, as in Transit Simple prototype. All money and records
/// are supplied by the host; no cash/full mode, reports or journal tabs.
class PersonDetailsPage extends StatelessWidget {
  const PersonDetailsPage({super.key, required this.person, required this.query,
    required this.received, required this.paid, required this.rows, required this.total,
    required this.onQueryChanged, required this.onBack, required this.onTransaction,
    required this.onOpenTransaction, required this.onStatement, required this.onEdit,
    required this.onDelete, this.onCargo, this.loading = false});
  final PersonViewData person;
  final PersonHistoryQuery query;
  final String received, paid;
  final List<PersonTransactionViewData> rows;
  final int total;
  final ValueChanged<PersonHistoryQuery> onQueryChanged;
  final VoidCallback onBack, onStatement, onEdit, onDelete;
  final VoidCallback? onCargo;
  final ValueChanged<PersonTransactionKind> onTransaction;
  final ValueChanged<PersonTransactionViewData> onOpenTransaction;
  final bool loading;

  Future<void> _filters(BuildContext context) async {
    var draft = query;
    final result = await showModalBottomSheet<PersonHistoryQuery>(
      context: context, useSafeArea: true, isScrollControlled: true,
      builder: (context) => StatefulBuilder(builder: (context, setSheetState) {
        Future<void> pick(bool from) async {
          final initial = (from ? draft.from : draft.to) ?? DateTime.now();
          final picked = await showDatePicker(context: context, initialDate: initial,
            firstDate: DateTime(1900), lastDate: DateTime(2200));
          if (picked == null || !context.mounted) return;
          setSheetState(() {
            draft = from
              ? draft.copyWith(from: picked, clearTo: draft.to != null && picked.isAfter(draft.to!))
              : draft.copyWith(to: picked, clearFrom: draft.from != null && picked.isBefore(draft.from!));
          });
        }
        String date(DateTime? d) => d == null ? '—' : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        return Directionality(textDirection: TextDirection.rtl,
          child: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(listText(context, 'فیلتر معاملات', 'د معاملو چاڼ'),
                style: Theme.of(context).textTheme.titleMedium),
              Wrap(spacing: 8, children: [
                ChoiceChip(label: Text(listText(context, 'همه', 'ټول')),
                  selected: draft.kind == null,
                  onSelected: (_) => setSheetState(() => draft = draft.copyWith(clearKind: true))),
                for (final kind in PersonTransactionKind.values)
                  ChoiceChip(label: Text(transactionLabel(context, kind)), selected: draft.kind == kind,
                    onSelected: (_) => setSheetState(() => draft = draft.copyWith(kind: kind))),
              ]),
              ListTile(onTap: () => pick(true), title: Text(listText(context, 'از تاریخ', 'له نېټې')),
                subtitle: Text(date(draft.from), textDirection: TextDirection.ltr),
                trailing: draft.from == null ? null : IconButton(icon: const Icon(Icons.close),
                  tooltip: listText(context, 'پاک کردن', 'پاکول'),
                  onPressed: () => setSheetState(() => draft = draft.copyWith(clearFrom: true)))),
              ListTile(onTap: () => pick(false), title: Text(listText(context, 'تا تاریخ', 'تر نېټې')),
                subtitle: Text(date(draft.to), textDirection: TextDirection.ltr),
                trailing: draft.to == null ? null : IconButton(icon: const Icon(Icons.close),
                  tooltip: listText(context, 'پاک کردن', 'پاکول'),
                  onPressed: () => setSheetState(() => draft = draft.copyWith(clearTo: true)))),
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () => setSheetState(() => draft = draft.copyWith(clearKind: true, clearFrom: true, clearTo: true)),
                  child: Text(listText(context, 'پاک کردن', 'پاکول')))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(onPressed: () => Navigator.pop(context, draft),
                  child: Text(listText(context, 'تطبیق', 'پلي کول')))),
              ]),
            ]),
          )),
        );
      }),
    );
    if (result != null) onQueryChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = balanceColor(context, person.status);
    final surface = theme.brightness == Brightness.dark ? theme.colorScheme.surfaceContainerLow : Colors.white;
    Widget metric(String label, String amount, FinanceVisualKind kind) => Expanded(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: theme.textTheme.labelSmall),
        SizedBox(width: double.infinity, child: FittedBox(fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(amount, style: TextStyle(fontWeight: FontWeight.w800,
            color: FinanceCardStyle.readable(context, FinanceCardStyle.accent(context, kind), surface))))),
      ],
    ));
    return Directionality(textDirection: TextDirection.rtl,
      child: Padding(padding: const EdgeInsets.all(8),
        child: CompactCardTable<PersonTransactionViewData>(
          rows: rows, loading: loading,
          emptyLabel: listText(context, 'هنوز عملیاتی ثبت نشده است', 'تر اوسه عملیات نه دي ثبت شوي'),
          header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              IconButton(onPressed: onBack, icon: const BackButtonIcon(),
                tooltip: listText(context, 'برگشت', 'بېرته')),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(person.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                Text([person.phone, person.code].where((v) => v.isNotEmpty).join(' · '),
                  textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall),
              ])),
              IconButton(onPressed: onStatement, icon: const Icon(Icons.description_outlined),
                tooltip: listText(context, 'صورت حساب', 'د حساب صورت')),
              PopupMenuButton<String>(
                tooltip: listText(context, 'بیشتر', 'نور'),
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                  if (value == 'cargo') onCargo?.call();
                },
                itemBuilder: (_) => [
                  if (person.address.isNotEmpty)
                    PopupMenuItem(enabled: false, child: Text(person.address)),
                  if (person.description.isNotEmpty)
                    PopupMenuItem(enabled: false, child: Text(person.description)),
                  PopupMenuItem(value: 'edit', child: Text(listText(context, 'ویرایش', 'سمون'))),
                  if (onCargo != null)
                    PopupMenuItem(value: 'cargo', child: Text(listText(context, 'پرونده تاجر', 'د سوداګر دوسیه'))),
                  PopupMenuItem(value: 'delete', child: Text(listText(context, 'حذف', 'لرې کول'))),
                ],
              ),
            ]),
            const SizedBox(height: 4),
            FinanceSurface(child: Column(children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(listText(context, 'مانده حساب', 'د حساب پاتې'), style: theme.textTheme.labelSmall),
                  SizedBox(width: double.infinity, child: FittedBox(fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(person.balance, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                      color: FinanceCardStyle.readable(context, color, surface))))),
                  Text(balanceLabel(context, person.status), style: TextStyle(fontSize: 11, color: color)),
                ])),
                const SizedBox(width: 8),
                DropdownButton<PersonCurrency>(value: query.currency, isDense: true,
                  items: [for (final c in PersonCurrency.values)
                    DropdownMenuItem(value: c, child: Text(currencyLabel(context, c)))],
                  onChanged: (c) { if (c != null) onQueryChanged(query.copyWith(currency: c)); }),
              ]),
              const Divider(height: 12),
              Row(children: [
                metric(listText(context, 'مجموع دریافت', 'ټولې ترلاسه شوې پیسې'), received, FinanceVisualKind.receive),
                const SizedBox(width: 8),
                metric(listText(context, 'مجموع پرداخت', 'ټولې ورکړې'), paid, FinanceVisualKind.payment),
              ]),
            ])),
            const SizedBox(height: 8),
            Row(children: [
              for (final kind in PersonTransactionKind.values) ...[
                Expanded(child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FinanceCardStyle.readable(context,
                      FinanceCardStyle.accent(context, transactionVisual(kind)), theme.colorScheme.surface),
                    minimumSize: const Size(0, 44)),
                  onPressed: () => onTransaction(kind),
                  icon: Icon(FinanceCardStyle.identity(transactionVisual(kind)).$2, size: 19),
                  label: Text(transactionLabel(context, kind)))),
                if (kind == PersonTransactionKind.receive) const SizedBox(width: 8),
              ],
            ]),
            const SizedBox(height: 4),
            AppSearchField(value: query.search, activeFilters: query.activeFilters,
              onChanged: (value) => onQueryChanged(query.copyWith(search: value)),
              onFilterPressed: () => _filters(context)),
          ]),
          footer: CompactPageFooter(page: query.page, pageSize: query.pageSize, total: total,
            onPage: (page) => onQueryChanged(query.copyWith(page: page)),
            onPageSize: (size) => onQueryChanged(query.copyWith(pageSize: size))),
          itemBuilder: (_, row) => CashJournalCard(key: ValueKey(row.id),
            kind: transactionVisual(row.kind), title: row.title, amount: row.amount,
            date: row.date, description: row.description,
            operationLabel: transactionLabel(context, row.kind), onTap: () => onOpenTransaction(row)),
        ),
      ),
    );
  }
}
