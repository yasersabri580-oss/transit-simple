import 'package:flutter/material.dart';
import '../../../core/widgets/compact_list_controls.dart';
import '../../local_finance/presentation/cash_journal_card.dart';

/// Presentation values only; not database entities or an accounting engine.
enum PersonCurrency { afn, usd, irt, eur }
enum PersonBalanceStatus { debtor, creditor, settled }
enum PersonTransactionKind { receive, payment }

String currencyLabel(BuildContext context, PersonCurrency currency) => switch (currency) {
  PersonCurrency.afn => listText(context, 'افغانی', 'افغانۍ'),
  PersonCurrency.usd => listText(context, 'دالر', 'ډالر'),
  PersonCurrency.irt => 'تومان',
  PersonCurrency.eur => 'یورو',
};
String balanceLabel(BuildContext context, PersonBalanceStatus status) => switch (status) {
  PersonBalanceStatus.debtor => listText(context, 'بدهکار', 'پوروړی'),
  PersonBalanceStatus.creditor => listText(context, 'طلبکار', 'پور غوښتونکی'),
  PersonBalanceStatus.settled => 'تصفیه',
};
String transactionLabel(BuildContext context, PersonTransactionKind kind) =>
    kind == PersonTransactionKind.receive
      ? listText(context, 'دریافت', 'ترلاسه کول')
      : listText(context, 'پرداخت', 'ورکړه');
FinanceVisualKind transactionVisual(PersonTransactionKind kind) =>
    kind == PersonTransactionKind.receive ? FinanceVisualKind.receive : FinanceVisualKind.payment;
Color balanceColor(BuildContext context, PersonBalanceStatus status) => switch (status) {
  PersonBalanceStatus.debtor => FinanceCardStyle.accent(context, FinanceVisualKind.receive),
  PersonBalanceStatus.creditor => FinanceCardStyle.accent(context, FinanceVisualKind.payment),
  PersonBalanceStatus.settled => FinanceCardStyle.muted(context),
};

class PersonViewData {
  const PersonViewData({required this.id, required this.name, required this.code,
    required this.balance, required this.status, this.phone = '', this.address = '',
    this.description = ''});
  final Object id;
  final String name, code, phone, address, description, balance;
  final PersonBalanceStatus status;
}
class PersonTransactionViewData {
  const PersonTransactionViewData({required this.id, required this.kind,
    required this.title, required this.amount, required this.date, this.description});
  final Object id;
  final PersonTransactionKind kind;
  final String title, amount, date;
  final String? description;
}

/// Query contracts: changes reset page when scope/search changes.
/// The host supplies active records and computed amounts in the selected currency.
class PersonsQuery {
  const PersonsQuery({this.currency = PersonCurrency.afn, this.search = '',
    this.status, this.page = 1, this.pageSize = 20});
  final PersonCurrency currency;
  final String search;
  final PersonBalanceStatus? status;
  final int page, pageSize;
  PersonsQuery copyWith({PersonCurrency? currency, String? search,
    PersonBalanceStatus? status, bool clearStatus = false, int? page, int? pageSize}) =>
      PersonsQuery(currency: currency ?? this.currency, search: search ?? this.search,
        status: clearStatus ? null : status ?? this.status,
        page: page ?? 1, pageSize: pageSize ?? this.pageSize);
}
class PersonHistoryQuery {
  const PersonHistoryQuery({this.currency = PersonCurrency.afn, this.search = '',
    this.kind, this.from, this.to, this.page = 1, this.pageSize = 20});
  final PersonCurrency currency;
  final String search;
  final PersonTransactionKind? kind;
  final DateTime? from, to;
  final int page, pageSize;
  int get activeFilters => (kind == null ? 0 : 1) + (from == null ? 0 : 1) + (to == null ? 0 : 1);
  PersonHistoryQuery copyWith({PersonCurrency? currency, String? search,
    PersonTransactionKind? kind, bool clearKind = false,
    DateTime? from, DateTime? to, bool clearFrom = false, bool clearTo = false,
    int? page, int? pageSize}) => PersonHistoryQuery(
      currency: currency ?? this.currency, search: search ?? this.search,
      kind: clearKind ? null : kind ?? this.kind,
      from: clearFrom ? null : from ?? this.from, to: clearTo ? null : to ?? this.to,
      page: page ?? 1, pageSize: pageSize ?? this.pageSize);
}
