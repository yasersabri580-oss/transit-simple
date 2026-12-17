import 'package:flutter/material.dart';
import '../person_view_data.dart';
import '../../../../core/widgets/primitives/app_surfaces.dart';
import '../../../local_finance/presentation/cash_journal_card.dart';

/// New card, faithful to Simple prototype fin-row: identity and balance only.
class PersonCard extends StatelessWidget {
  const PersonCard({super.key, required this.person, required this.onTap});
  final PersonViewData person;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = balanceColor(context, person.status);
    final surface = Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.surfaceContainerLow : Colors.white;
    return AppCard(onTap: onTap, child: Row(children: [
      Expanded(flex: 3, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(person.name, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text([person.phone, person.code].where((v) => v.isNotEmpty).join(' · '),
            textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: FinanceCardStyle.muted(context))),
        ],
      )),
      const SizedBox(width: 8),
      Expanded(flex: 2, child: Column(
        crossAxisAlignment: CrossAxisAlignment.end, children: [
          SizedBox(width: double.infinity, child: FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd,
            child: Text(person.balance, style: TextStyle(fontSize: 15,
              fontWeight: FontWeight.w800, color: FinanceCardStyle.readable(context, color, surface))),
          )),
          Text(balanceLabel(context, person.status),
            style: TextStyle(fontSize: 11, color: FinanceCardStyle.readable(context, color, surface))),
        ],
      )),
    ]));
  }
}
