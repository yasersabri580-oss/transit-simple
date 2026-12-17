import 'package:flutter/material.dart';

/// Mobile presentation primitives adapted from Transity AppSearchField and
/// PartyMobileFooter. The caller owns query state, data, and pagination.
String listText(BuildContext context, String fa, String ps) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'ps' ? ps : fa;

class AppSearchField extends StatefulWidget {
  const AppSearchField({super.key, required this.value, required this.onChanged,
    required this.onFilterPressed, this.activeFilters = 0});
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterPressed;
  final int activeFilters;
  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}
class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.value = TextEditingValue(text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length));
    }
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: _controller, onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        isDense: true, filled: true, fillColor: cs.surfaceContainerLow,
        hintText: listText(context, 'جستجو', 'لټون'),
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: IconButton(
          tooltip: listText(context, 'فیلترها', 'چاڼګرونه'),
          onPressed: widget.onFilterPressed,
          icon: widget.activeFilters == 0
              ? const Icon(Icons.filter_list_rounded)
              : Badge(label: Text('${widget.activeFilters}'),
                  child: const Icon(Icons.filter_list_rounded)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.outlineVariant)),
      ),
    );
  }
}

class CompactPageFooter extends StatelessWidget {
  const CompactPageFooter({super.key, required this.page, required this.pageSize,
    required this.total, required this.onPage, required this.onPageSize});
  final int page, pageSize, total;
  final ValueChanged<int> onPage, onPageSize;
  static const sizes = [10, 20, 50, 100];
  @override
  Widget build(BuildContext context) {
    final pages = total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;
    return Row(children: [
      Expanded(flex: 2, child: Tooltip(
        message: listText(context, 'ردیف در صفحه', 'په پاڼه کې کتارونه'),
        child: SizedBox(height: 44, child: DropdownButton<int>(
          isDense: true, isExpanded: true, value: pageSize,
          underline: const SizedBox.shrink(),
          items: [for (final size in sizes)
            DropdownMenuItem(value: size, child: Text('$size'))],
          onChanged: (value) { if (value != null) onPageSize(value); },
        )),
      )),
      const SizedBox(width: 4), const Spacer(),
      Expanded(flex: 4, child: Row(children: [
        IconButton(
          tooltip: listText(context, 'صفحه قبل', 'مخکینۍ پاڼه'),
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          onPressed: page > 1 ? () => onPage(page - 1) : null,
          icon: const BackButtonIcon(),
        ),
        Expanded(child: Tooltip(message: '$page / $pages · $total',
          child: Text('$page/$pages', textAlign: TextAlign.center, maxLines: 1,
            textDirection: TextDirection.ltr))),
        IconButton(
          tooltip: listText(context, 'صفحه بعد', 'بله پاڼه'),
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          onPressed: page < pages ? () => onPage(page + 1) : null,
          icon: Transform.flip(flipX: true, child: const BackButtonIcon()),
        ),
      ])),
    ]);
  }
}

/// The compact (mobile-card) branch of the original table pattern: search
/// and filters above, scrollable page of records, stable pagination below.
/// Rows are already filtered, ordered, and paged by the host.
class CompactCardTable<T> extends StatelessWidget {
  const CompactCardTable({super.key, required this.rows, required this.itemBuilder,
    required this.header, required this.footer, required this.emptyLabel,
    this.loading = false});
  final List<T> rows;
  final Widget Function(BuildContext, T) itemBuilder;
  final Widget header, footer;
  final String emptyLabel;
  final bool loading;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      header, const SizedBox(height: 8),
      Expanded(child: loading
        ? const Center(child: CircularProgressIndicator())
        : rows.isEmpty ? Center(child: Text(emptyLabel))
        : ListView.separated(
          padding: const EdgeInsets.only(bottom: 8),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) => itemBuilder(context, rows[i]),
        )),
      footer,
    ],
  );
}
