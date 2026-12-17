import 'package:flutter/material.dart';

/// Presentation-only operation identifiers. They do not define ledger signs.
enum FinanceVisualKind { receive, payment, expense, income, addition }

/// Adapted from Transity FinanceSemanticColors: preserve protected accents.
abstract final class FinanceCardStyle {
  static (Color, IconData) identity(FinanceVisualKind kind) => switch (kind) {
    FinanceVisualKind.receive => (const Color(0xffb81325), Icons.north_east_rounded),
    FinanceVisualKind.payment => (const Color(0xff08784d), Icons.south_rounded),
    FinanceVisualKind.expense => (const Color(0xff8a6800), Icons.receipt_long_outlined),
    FinanceVisualKind.income => (const Color(0xff086bc9), Icons.trending_up_rounded),
    FinanceVisualKind.addition => (const Color(0xff086bc9), Icons.account_balance_wallet_outlined),
  };

  static Color accent(BuildContext context, FinanceVisualKind kind) {
    final color = identity(kind).$1;
    if (Theme.of(context).brightness != Brightness.dark) return color;
    return color == const Color(0xff086bc9)
        ? const Color(0xff7fa9ff)
        : Color.lerp(color, Colors.white, .32)!;
  }

  static Color readable(BuildContext context, Color color, Color surface) {
    final a = color.computeLuminance();
    final b = surface.computeLuminance();
    final contrast = a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
    return contrast >= 4.5 ? color : ink(context);
  }

  static Color ink(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.onSurface
          : const Color(0xff14213a);
  static Color muted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.onSurfaceVariant
          : const Color(0xff657285);
}

/// Shared compact surface; no original app DI, permissions or finance models.
class FinanceSurface extends StatelessWidget {
  const FinanceSurface({super.key, required this.child, this.onTap,
    this.padding = const EdgeInsets.all(8), this.selected = false});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: selected ? cs.primary :
        theme.brightness == Brightness.dark ? cs.outlineVariant : const Color(0xffe6edf5)),
    );
    final content = Padding(padding: padding, child: child);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: selected ? cs.primaryContainer :
        theme.brightness == Brightness.dark ? cs.surfaceContainerLow : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// Shared visual port of the original mobile CashJournalCard.
/// All fields are already localized/formatted by the caller. No amount
/// parsing, accounting, historical balance, sync or detail-sheet policy here.
class CashJournalCard extends StatelessWidget {
  const CashJournalCard({
    super.key, required this.kind, required this.title,
    required this.amount, required this.date, required this.onTap,
    this.description, this.creator, this.operationLabel,
  });

  final FinanceVisualKind kind;
  final String title, amount, date;
  final String? description, creator, operationLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = FinanceCardStyle.accent(context, kind);
    final surface = Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.surfaceContainerLow : Colors.white;
    final foreground = FinanceCardStyle.readable(context, color, surface);
    final muted = FinanceCardStyle.muted(context);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: FinanceCardStyle.ink(context), fontSize: 13, fontWeight: FontWeight.w800)),
        if (operationLabel?.isNotEmpty == true)
          Text(operationLabel!, style: TextStyle(color: foreground, fontSize: 11, fontWeight: FontWeight.w700)),
        if (description?.isNotEmpty == true)
          Text(description!, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted, fontSize: 11)),
        if (date.isNotEmpty)
          Text(date, style: TextStyle(color: muted, fontSize: 10)),
      ],
    );
    final value = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(amount, textAlign: TextAlign.end,
          style: TextStyle(color: foreground, fontSize: 15, fontWeight: FontWeight.w800)),
        if (creator?.isNotEmpty == true)
          Text(creator!, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted, fontSize: 11)),
      ],
    );
    return FinanceSurface(
      onTap: onTap,
      child: LayoutBuilder(builder: (context, bounds) {
        final stacked = bounds.maxWidth < 270 * MediaQuery.textScalerOf(context).scale(1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Container(
                width: 33, height: 33,
                decoration: BoxDecoration(color: color.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(9)),
                child: Icon(FinanceCardStyle.identity(kind).$2, color: color, size: 19),
              ),
              const SizedBox(width: 8),
              Expanded(child: details),
              if (!stacked) ...[const SizedBox(width: 6), Flexible(child: value)],
            ]),
            if (stacked) ...[const SizedBox(height: 4),
              Align(alignment: AlignmentDirectional.centerEnd, child: value)],
          ],
        );
      }),
    );
  }
}
