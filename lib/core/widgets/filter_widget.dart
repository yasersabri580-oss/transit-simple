// filter_widget.dart
//
// A production-ready, fully dynamic filter + sort widget.
// 100% theme-driven — reads every colour, radius, shadow from your ThemeData.
//
// ── What's included ───────────────────────────────────────────────────────────
//   FilterConfig          – declare your filter sections declaratively
//   FilterState           – immutable snapshot of all active filters
//   FilterBar             – inline header bar: "Filter" button + active chips
//   FilterBottomSheet     – the slide-up panel (call FilterBar or use manually)
//   FilterSection         – a titled group of options inside the sheet
//
// ── Supported option types ────────────────────────────────────────────────────
//   FilterOptionType.radio      – pick one (like sort-by)
//   FilterOptionType.checkbox   – pick many
//   FilterOptionType.toggle     – on/off switch
//   FilterOptionType.dateRange  – start/end date picker pair  (placeholder slot)
//   FilterOptionType.custom     – bring your own Widget builder
//
// ── Usage ─────────────────────────────────────────────────────────────────────
//   FilterBar(
//     config: myFilterConfig,
//     state: _filterState,
//     onChanged: (newState) => setState(() => _filterState = newState),
//   )
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/core/helper/date_conversion_helper.dart';
import 'package:transit/core/responsive/responsive_helper.dart';
import 'package:transit/core/widgets/compound/app_pickers.dart';
import 'package:transit/l10n/app_localizations.dart';

// ─── Option type ──────────────────────────────────────────────────────────────

enum FilterOptionType { radio, checkbox, toggle, dateRange, custom }

// ─── Data models ──────────────────────────────────────────────────────────────

/// One selectable option inside a [FilterSection].
class FilterOption {
  const FilterOption({
    required this.id,
    required this.label,
    this.icon,
    this.subtitle,
  });

  final String id;
  final String label;
  final IconData? icon;
  final String? subtitle;
}

/// A titled group of options shown as a section in the filter panel.
class FilterSection {
  const FilterSection({
    required this.id,
    required this.title,
    required this.type,
    this.options = const [],
    this.icon,
    this.customBuilder,
    this.collapsible = false,
    this.calendarType = CalendarType.gregorian,
    this.dateFormatter,
  }) : assert(
         type != FilterOptionType.custom || customBuilder != null,
         'customBuilder is required for FilterOptionType.custom',
       );

  final String id;
  final String title;
  final FilterOptionType type;
  final List<FilterOption> options;
  final IconData? icon;

  /// Only used when [type] == [FilterOptionType.custom].
  final Widget Function(FilterState state, ValueChanged<FilterState> onChanged)?
  customBuilder;

  /// Whether the section can be collapsed.
  final bool collapsible;
  final CalendarType calendarType;
  final String Function(DateTime value)? dateFormatter;
}

/// Top-level config passed to [FilterBar] / [FilterBottomSheet].
///
/// ⚠️ All string fields must be localized before passing.
class FilterConfig {
  const FilterConfig({
    required this.sections,
    required this.title,
    required this.applyLabel,
    required this.resetLabel,
  });

  final List<FilterSection> sections;
  final String title;
  final String applyLabel;
  final String resetLabel;
}

/// Immutable snapshot of all active filter values.
class FilterState {
  const FilterState({
    this.radioSelections = const {},
    this.checkboxSelections = const {},
    this.toggleSelections = const {},
    this.dateRanges = const {},
    this.customData = const {},
  });

  /// section.id → selected option.id
  final Map<String, String> radioSelections;

  /// section.id → Set of selected option.id
  final Map<String, Set<String>> checkboxSelections;

  /// section.id → bool
  final Map<String, bool> toggleSelections;

  /// section.id → (start, end)
  final Map<String, (DateTime?, DateTime?)> dateRanges;

  /// section.id → arbitrary value (for custom sections)
  final Map<String, dynamic> customData;

  bool get isEmpty =>
      radioSelections.isEmpty &&
      checkboxSelections.values.every((s) => s.isEmpty) &&
      toggleSelections.values.every((v) => !v) &&
      dateRanges.values.every((r) => r.$1 == null && r.$2 == null);

  int get activeCount {
    var n = 0;
    n += radioSelections.length;
    for (final s in checkboxSelections.values) {
      n += s.length;
    }
    n += toggleSelections.values.where((v) => v).length;
    n += dateRanges.values.where((r) => r.$1 != null || r.$2 != null).length;
    return n;
  }

  FilterState copyWith({
    Map<String, String>? radioSelections,
    Map<String, Set<String>>? checkboxSelections,
    Map<String, bool>? toggleSelections,
    Map<String, (DateTime?, DateTime?)>? dateRanges,
    Map<String, dynamic>? customData,
  }) => FilterState(
    radioSelections: radioSelections ?? Map.from(this.radioSelections),
    checkboxSelections: checkboxSelections ?? Map.from(this.checkboxSelections),
    toggleSelections: toggleSelections ?? Map.from(this.toggleSelections),
    dateRanges: dateRanges ?? Map.from(this.dateRanges),
    customData: customData ?? Map.from(this.customData),
  );

  FilterState clearSection(String sectionId) {
    return FilterState(
      radioSelections: Map.from(radioSelections)..remove(sectionId),
      checkboxSelections: Map.from(checkboxSelections)
        ..update(sectionId, (_) => {}, ifAbsent: () => {}),
      toggleSelections: Map.from(toggleSelections)..remove(sectionId),
      dateRanges: Map.from(dateRanges)..remove(sectionId),
      customData: Map.from(customData)..remove(sectionId),
    );
  }

  FilterState get cleared => const FilterState();

  /// Returns human-readable chip labels for all active filters.
  List<FilterActiveChip> activeChips(FilterConfig config) {
    final chips = <FilterActiveChip>[];

    for (final section in config.sections) {
      switch (section.type) {
        case FilterOptionType.radio:
          final id = radioSelections[section.id];
          if (id != null) {
            final opt = section.options.firstWhere(
              (o) => o.id == id,
              orElse: () => FilterOption(id: id, label: id),
            );
            chips.add(
              FilterActiveChip(
                sectionId: section.id,
                optionId: id,
                label: '${section.title}: ${opt.label}',
              ),
            );
          }
        case FilterOptionType.checkbox:
          final ids = checkboxSelections[section.id] ?? {};
          for (final id in ids) {
            final opt = section.options.firstWhere(
              (o) => o.id == id,
              orElse: () => FilterOption(id: id, label: id),
            );
            chips.add(
              FilterActiveChip(
                sectionId: section.id,
                optionId: id,
                label: opt.label,
              ),
            );
          }
        case FilterOptionType.toggle:
          if (toggleSelections[section.id] == true) {
            chips.add(
              FilterActiveChip(
                sectionId: section.id,
                optionId: section.id,
                label: section.title,
              ),
            );
          }
        case FilterOptionType.dateRange:
          final range = dateRanges[section.id];
          if (range != null && (range.$1 != null || range.$2 != null)) {
            String formatDate(DateTime value) =>
                section.dateFormatter?.call(value) ??
                DateConversionHelper.format(
                  value,
                  section.calendarType,
                  style: DateFormatStyle.numeric,
                );
            final start = range.$1 != null ? formatDate(range.$1!) : '…';
            final end = range.$2 != null ? formatDate(range.$2!) : '…';
            chips.add(
              FilterActiveChip(
                sectionId: section.id,
                optionId: section.id,
                label: '$start – $end',
              ),
            );
          }
        case FilterOptionType.custom:
          break;
      }
    }
    return chips;
  }
}

class FilterActiveChip {
  const FilterActiveChip({
    required this.sectionId,
    required this.optionId,
    required this.label,
  });
  final String sectionId;
  final String optionId;
  final String label;
}

// ─── Filter Bar ───────────────────────────────────────────────────────────────

/// The inline header widget: a "Filter" icon button + scrollable active chips.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.config,
    required this.state,
    required this.onChanged,
    this.trailing,
  });

  final FilterConfig config;
  final FilterState state;
  final ValueChanged<FilterState> onChanged;

  /// Optional extra widget shown at the far end of the bar (e.g. a view-mode toggle).
  final Widget? trailing;

  Future<void> _openSheet(BuildContext context) async {
    final result = ResponsiveHelper.of(context).isCompact
        ? await showModalBottomSheet<FilterState>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) =>
                FilterBottomSheet(config: config, initialState: state),
          )
        : await showDialog<FilterState>(
            context: context,
            builder: (_) => Dialog(
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: 560,
                child: FilterBottomSheet(
                  config: config,
                  initialState: state,
                  dialog: true,
                ),
              ),
            ),
          );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final chips = state.activeChips(config);
    final count = state.activeCount;

    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: 48,
        child: Row(
          children: [
            // ── Filter button ──────────────────────────────────────────────────
            FilterIconButton(
              count: count,
              onTap: () => _openSheet(context),
              theme: theme,
            ),
            const SizedBox(width: 8),

            // ── Active chip strip ──────────────────────────────────────────────
            Expanded(
              child: chips.isEmpty
                  ? Text(
                      l10n.flt_noActiveFilters,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant.withOpacity(0.5),
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: chips.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) => _ActiveFilterChip(
                        chip: chips[i],
                        state: state,
                        config: config,
                        onRemove: onChanged,
                        theme: theme,
                      ),
                    ),
            ),

            // ── Clear all ──────────────────────────────────────────────────────
            if (count > 0) ...[
              const SizedBox(width: 8),
              if (constraints.maxWidth < 400)
                IconButton(
                  tooltip: config.resetLabel,
                  icon: const Icon(Icons.filter_alt_off_outlined),
                  onPressed: () => onChanged(state.cleared),
                )
              else
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onChanged(state.cleared),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      l10n.flt_clearAll,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],

            if (trailing != null) ...[const SizedBox(width: 4), trailing!],
          ],
        ),
      ),
    );
  }
}

// ─── Filter icon button ───────────────────────────────────────────────────────

class FilterIconButton extends StatelessWidget {
  const FilterIconButton({
    super.key,
    required this.count,
    required this.onTap,
    required this.theme,
  });

  final int count;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    final hasFilters = count > 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: hasFilters
              ? cs.primaryContainer
              : cs.surfaceContainerHighest.withOpacity(0.6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasFilters
                ? cs.primary.withOpacity(0.4)
                : cs.outlineVariant.withOpacity(0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 18,
              color: hasFilters ? cs.primary : cs.onSurfaceVariant,
            ),
            if (hasFilters) ...[
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey(count),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Active chip ──────────────────────────────────────────────────────────────

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({
    required this.chip,
    required this.state,
    required this.config,
    required this.onRemove,
    required this.theme,
  });

  final FilterActiveChip chip;
  final FilterState state;
  final FilterConfig config;
  final ValueChanged<FilterState> onRemove;
  final ThemeData theme;

  FilterState _removeChip() {
    final section = config.sections.firstWhere(
      (s) => s.id == chip.sectionId,
      orElse: () => FilterSection(
        id: chip.sectionId,
        title: '',
        type: FilterOptionType.radio,
      ),
    );
    switch (section.type) {
      case FilterOptionType.radio:
        final map = Map<String, String>.from(state.radioSelections)
          ..remove(chip.sectionId);
        return state.copyWith(radioSelections: map);
      case FilterOptionType.checkbox:
        final sets = Map<String, Set<String>>.from(state.checkboxSelections);
        sets[chip.sectionId] = Set.from(sets[chip.sectionId] ?? {})
          ..remove(chip.optionId);
        return state.copyWith(checkboxSelections: sets);
      case FilterOptionType.toggle:
        final map = Map<String, bool>.from(state.toggleSelections)
          ..remove(chip.sectionId);
        return state.copyWith(toggleSelections: map);
      case FilterOptionType.dateRange:
        final map = Map<String, (DateTime?, DateTime?)>.from(state.dateRanges)
          ..remove(chip.sectionId);
        return state.copyWith(dateRanges: map);
      case FilterOptionType.custom:
        return state;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 10, 4),
        decoration: BoxDecoration(
          color: cs.secondaryContainer.withOpacity(0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.secondary.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => onRemove(_removeChip()),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: cs.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              chip.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bottom sheet ─────────────────────────────────────────────────────────────

/// The full filter panel. Normally opened by [FilterBar] automatically.
/// Can also be used standalone via [showModalBottomSheet].
class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.config,
    required this.initialState,
    this.dialog = false,
  });

  final FilterConfig config;
  final FilterState initialState;
  final bool dialog;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late FilterState _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialState;
  }

  void _apply() => Navigator.of(context).pop(_draft);
  void _reset() => setState(() => _draft = const FilterState());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final mq = MediaQuery.of(context);

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: widget.dialog
            ? BorderRadius.circular(24)
            : const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.88),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ──────────────────────────────────────────────────
          if (!widget.dialog)
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

          // ── Header ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 20, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.config.title,
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                if (_draft.activeCount > 0)
                  TextButton.icon(
                    onPressed: _reset,
                    icon: Icon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: cs.error,
                    ),
                    label: Text(
                      widget.config.resetLabel,
                      style: TextStyle(color: cs.error, fontSize: 13),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Divider(height: 1, color: cs.outlineVariant.withOpacity(0.4)),

          // ── Sections ─────────────────────────────────────────────────────
          Flexible(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              shrinkWrap: true,
              itemCount: widget.config.sections.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: cs.outlineVariant.withOpacity(0.3),
              ),
              itemBuilder: (_, i) => _SectionWidget(
                section: widget.config.sections[i],
                state: _draft,
                onChanged: (s) => setState(() => _draft = s),
                theme: theme,
              ),
            ),
          ),

          // ── Footer ───────────────────────────────────────────────────────
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.config.applyLabel,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_draft.activeCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.onPrimary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_draft.activeCount}',
                            style: TextStyle(
                              color: cs.onPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section widget ───────────────────────────────────────────────────────────

class _SectionWidget extends StatefulWidget {
  const _SectionWidget({
    required this.section,
    required this.state,
    required this.onChanged,
    required this.theme,
  });

  final FilterSection section;
  final FilterState state;
  final ValueChanged<FilterState> onChanged;
  final ThemeData theme;

  @override
  State<_SectionWidget> createState() => _SectionWidgetState();
}

class _SectionWidgetState extends State<_SectionWidget>
    with SingleTickerProviderStateMixin {
  bool _expanded = true;
  late final AnimationController _animCtrl;
  late final Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1,
    );
    _expandAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() => _expanded = !_expanded);
    _expanded ? _animCtrl.forward() : _animCtrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final section = widget.section;
    final theme = widget.theme;
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Section header
        InkWell(
          onTap: section.collapsible ? _toggleExpanded : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                if (section.icon != null) ...[
                  Icon(section.icon, size: 18, color: cs.primary),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    section.title,
                    style: tt.labelLarge?.copyWith(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (section.collapsible)
                  AnimatedRotation(
                    turns: _expanded ? 0 : -0.25,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Section body (collapsible)
        SizeTransition(
          sizeFactor: _expandAnim,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildBody(l10n, section, theme, cs, tt),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(
    AppLocalizations l10n,
    FilterSection section,
    ThemeData theme,
    ColorScheme cs,
    TextTheme tt,
  ) {
    switch (section.type) {
      // ── Radio ────────────────────────────────────────────────────────────
      case FilterOptionType.radio:
        final selected = widget.state.radioSelections[section.id];
        return _WrapOptions(
          children: section.options.map((opt) {
            final isActive = opt.id == selected;
            return _OptionChip(
              label: opt.label,
              icon: opt.icon,
              isActive: isActive,
              theme: theme,
              onTap: () {
                final map = Map<String, String>.from(
                  widget.state.radioSelections,
                );
                if (isActive) {
                  map.remove(section.id);
                } else {
                  map[section.id] = opt.id;
                }
                widget.onChanged(widget.state.copyWith(radioSelections: map));
              },
            );
          }).toList(),
        );

      // ── Checkbox ─────────────────────────────────────────────────────────
      case FilterOptionType.checkbox:
        final selected = widget.state.checkboxSelections[section.id] ?? {};
        return _WrapOptions(
          children: section.options.map((opt) {
            final isActive = selected.contains(opt.id);
            return _OptionChip(
              label: opt.label,
              icon: opt.icon,
              isActive: isActive,
              theme: theme,
              onTap: () {
                final sets = Map<String, Set<String>>.from(
                  widget.state.checkboxSelections,
                );
                final current = Set<String>.from(sets[section.id] ?? {});
                isActive ? current.remove(opt.id) : current.add(opt.id);
                sets[section.id] = current;
                widget.onChanged(
                  widget.state.copyWith(checkboxSelections: sets),
                );
              },
            );
          }).toList(),
        );

      // ── Toggle ───────────────────────────────────────────────────────────
      case FilterOptionType.toggle:
        final isOn = widget.state.toggleSelections[section.id] ?? false;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  section.options.isNotEmpty
                      ? section.options.first.label
                      : section.title,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                ),
              ),
              Switch(
                value: isOn,
                onChanged: (v) {
                  final map = Map<String, bool>.from(
                    widget.state.toggleSelections,
                  )..[section.id] = v;
                  widget.onChanged(
                    widget.state.copyWith(toggleSelections: map),
                  );
                },
              ),
            ],
          ),
        );

      // ── Date range ─────────────────────────────────────────────────────
      case FilterOptionType.dateRange:
        final range = widget.state.dateRanges[section.id];
        final start = range?.$1;
        final end = range?.$2;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppDateRangePicker(
            startLabel: l10n.common_from,
            endLabel: l10n.common_to,
            selectDateHint: l10n.flt_selectDate,
            calendarType: section.calendarType,
            start: start,
            end: end,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onChanged: (newStart, newEnd) {
              final map = Map<String, (DateTime?, DateTime?)>.from(
                widget.state.dateRanges,
              )..[section.id] = (newStart, newEnd);
              widget.onChanged(widget.state.copyWith(dateRanges: map));
            },
          ),
        );

      // ── Custom ────────────────────────────────────────────────────────────
      case FilterOptionType.custom:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: section.customBuilder!(widget.state, widget.onChanged),
        );
    }
  }
}

// ─── Small reusable sub-widgets ───────────────────────────────────────────────

class _WrapOptions extends StatelessWidget {
  const _WrapOptions({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(spacing: 8, runSpacing: 8, children: children),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.isActive,
    required this.theme,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isActive;
  final ThemeData theme;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? cs.primaryContainer
                : cs.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? cs.primary : cs.outlineVariant.withOpacity(0.5),
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: isActive ? cs.primary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
              ],
              if (isActive) ...[
                Icon(Icons.check_rounded, size: 14, color: cs.primary),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isActive ? cs.primary : cs.onSurface,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
