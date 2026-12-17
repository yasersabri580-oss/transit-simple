import 'package:flutter/material.dart';
import '../../../../core/widgets/primitives/app_button.dart';
import '../../../../core/widgets/compact_list_controls.dart' hide AppSearchField;
import '../../../../core/widgets/compound/app_input_fields.dart' show AppSearchField;
import '../../../../core/widgets/compound/app_dialogs.dart' show AppBottomSheet;
import '../person_view_data.dart';
import '../widgets/person_card.dart';

/// Original Transity mobile list composition, with Simple-specific controls.
/// No AppBar currency/overview, role filters, contact or menu on list cards.
class PartiesPage extends StatelessWidget {
  const PartiesPage({super.key, required this.query, required this.rows,
    required this.total, required this.onQueryChanged, required this.onAdd,
    required this.onOpenPerson, this.loading = false});
  final PersonsQuery query;
  final List<PersonViewData> rows;
  final int total;
  final ValueChanged<PersonsQuery> onQueryChanged;
  final VoidCallback onAdd;
  final ValueChanged<PersonViewData> onOpenPerson;
  final bool loading;

  Future<void> _filters(BuildContext context) async {
    final result = await AppBottomSheet.show<PersonsQuery>(context,
      title: listText(context, 'فیلتر اشخاص', 'د اشخاصو چاڼ'), expand: false, body: Builder(builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(child: Padding(padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(title: Text(listText(context, 'همه', 'ټول')),
              selected: query.status == null,
              onTap: () => Navigator.pop(context, query.copyWith(clearStatus: true))),
            for (final status in PersonBalanceStatus.values)
              ListTile(title: Text(balanceLabel(context, status)),
                selected: query.status == status,
                onTap: () => Navigator.pop(context, query.copyWith(status: status))),
          ]),
        )),
      )));
    if (result != null) onQueryChanged(result);
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Padding(padding: const EdgeInsets.all(8),
      child: CompactCardTable<PersonViewData>(
        rows: rows, loading: loading,
        emptyLabel: listText(context, 'شخصی پیدا نشد', 'شخص ونه موندل شو'),
        header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('اشخاص', style: Theme.of(context).textTheme.titleLarge)),
            AppButton(onPressed: onAdd, icon: Icons.person_add_outlined,
              label: listText(context, 'افزودن', 'زیاتول')),
          ]),
          const SizedBox(height: 4),
          AppSearchField(initialValue: query.search, hint: listText(context, 'جستجو', 'لټون'), compact: true, debounce: Duration.zero,
            onChanged: (value) => onQueryChanged(query.copyWith(search: value)),
            onFilterPressed: () => _filters(context)),
          const SizedBox(height: 4),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
            for (final currency in PersonCurrency.values)
              Padding(padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(currencyLabel(context, currency)),
                  selected: currency == query.currency, showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onQueryChanged(query.copyWith(currency: currency)),
                )),
          ])),
        ]),
        footer: CompactPageFooter(page: query.page, pageSize: query.pageSize, total: total,
          onPage: (page) => onQueryChanged(query.copyWith(page: page)),
          onPageSize: (size) => onQueryChanged(query.copyWith(pageSize: size))),
        itemBuilder: (_, person) => PersonCard(key: ValueKey(person.id), person: person,
          onTap: () => onOpenPerson(person)),
      )),
  );
}
