import 'package:transit/core/helper/search_normalization.dart';
import 'package:flutter/material.dart';

import '../../responsive/responsive_helper.dart';
import '../app_tokens.dart';
import '../primitives/app_indicators.dart';
import '../search_dropdown.dart';
import 'app_dialogs.dart';
import 'app_input_fields.dart';

@immutable
class AppSelectItem<T> {
  const AppSelectItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.tone,
    this.badge,
    this.badgeTone,
    this.searchTerms = const [],
    this.enabled = true,
  });
  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final AppStatusTone? tone;
  final String? badge;
  final AppStatusTone? badgeTone;
  final List<String> searchTerms;
  final bool enabled;

  bool matches(String query) {
    final q = normalizeSearchText(query);
    final searchable = normalizeSearchText(
      [label, subtitle ?? '', ...searchTerms].join(' '),
    );
    return q.split(RegExp(r'\s+')).every(searchable.contains);
  }
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    required this.label,
    this.value,
    this.hint,
    this.labelAbove = false,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.validator,
    this.prefixIcon,
    this.focusNode,
    this.showLabel = true,
  });
  final List<AppSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String label;
  final String? hint;
  final bool labelAbove;
  final String? errorText;
  final bool enabled;
  final bool required;
  final FormFieldValidator<T>? validator;
  final IconData? prefixIcon;
  final FocusNode? focusNode;

  /// Compact selectors keep their accessible label without a floating caption.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final field = DropdownButtonFormField<T>(
      initialValue: value,
      focusNode: focusNode,
      isExpanded: true,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        isDense: labelAbove || !showLabel ? true : null,
        labelText: labelAbove || !showLabel
            ? null
            : (required ? '$label *' : label),
        errorMaxLines: 3,
        hintText: hint,
        errorText: errorText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item.value,
              enabled: item.enabled,
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    Icon(item.icon, size: 18),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Expanded(
                    child: Text(item.label, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: enabled ? onChanged : null,
      validator: validator,
    );
    if (!showLabel) return Semantics(label: label, child: field);
    return labelAbove
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                required ? '$label *' : label,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              field,
            ],
          )
        : field;
  }
}

class AppAsyncDropdown<T> extends StatelessWidget {
  const AppAsyncDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    required this.label,
    required this.searchHint,
    required this.emptyText,
    required this.clearTooltip,
    required this.openTooltip,
    required this.closeTooltip,
    required this.retryLabel,
    this.value,
    this.onSearchChanged,
    this.loading = false,
    this.loadErrorText,
    this.onRetry,
    this.onLoadMore,
    this.hasMore = false,
    this.enabled = true,
    this.required = false,
    this.retainSelectionOnSearch = false,
    this.errorText,
    this.prefixIcon,
    this.controller,
    this.focusNode,
    this.labelAbove = false,
    this.labelAction,
    this.clearable = true,
  });

  final List<AppSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final ValueChanged<String>? onSearchChanged;
  final String label;
  final String searchHint;
  final String emptyText;
  final String clearTooltip;
  final String openTooltip;
  final String closeTooltip;
  final String retryLabel;
  final bool loading;
  final String? loadErrorText;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;
  final bool hasMore;
  final bool enabled;
  final bool required;
  final bool retainSelectionOnSearch;
  final String? errorText;
  final IconData? prefixIcon;
  final SearchDropdownController<T>? controller;
  final FocusNode? focusNode;
  final bool labelAbove;
  final Widget? labelAction;
  final bool clearable;

  @override
  Widget build(BuildContext context) => SearchDropdown<T>(
    items: items
        .map(
          (item) => SearchDropdownItem<T>(
            value: item.value,
            label: item.label,
            subtitle: item.subtitle,
            icon: item.icon,
            tone: item.tone,
            badge: item.badge,
            badgeTone: item.badgeTone,
            enabled: item.enabled,
            searchTerms: item.searchTerms,
          ),
        )
        .toList(),
    onChanged: onChanged,
    onSearchChanged: onSearchChanged,
    initialValue: value,
    controller: controller,
    focusNode: focusNode,
    labelAbove: labelAbove,
    labelAction: labelAction,
    label: label,
    hint: searchHint,
    emptyText: emptyText,
    clearTooltip: clearTooltip,
    clearable: clearable,
    openTooltip: openTooltip,
    closeTooltip: closeTooltip,
    retryLabel: retryLabel,
    isLoading: loading,
    loadErrorText: loadErrorText,
    onRetry: onRetry,
    onLoadMore: onLoadMore,
    hasMore: hasMore,
    enabled: enabled,
    isRequired: required,
    retainSelectionOnSearch: retainSelectionOnSearch,
    errorText: errorText,
    prefixIcon: prefixIcon,
  );
}

class AppMultiSelect<T> extends StatelessWidget {
  const AppMultiSelect({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    required this.label,
    required this.searchHint,
    required this.emptyText,
    required this.doneLabel,
    required this.clearLabel,
    this.maxSelection,
    this.enabled = true,
  });
  final List<AppSelectItem<T>> items;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final String label;
  final String searchHint;
  final String emptyText;
  final String doneLabel;
  final String clearLabel;
  final int? maxSelection;
  final bool enabled;

  Future<void> _open(BuildContext context) async {
    var draft = Set<T>.from(selected);
    var query = '';
    final result = await AppBottomSheet.present<Set<T>>(
      context,
      showDragHandle: null,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) {
          final filtered = items.where((item) => item.matches(query)).toList();
          final content = Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: draft.isEmpty
                          ? null
                          : () => setState(draft.clear),
                      child: Text(clearLabel),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSearchField(
                  hint: searchHint,
                  debounce: Duration.zero,
                  onChanged: (value) => setState(() => query = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(child: Text(emptyText))
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, index) {
                            final item = filtered[index];
                            final checked = draft.contains(item.value);
                            final atLimit =
                                maxSelection != null &&
                                draft.length >= maxSelection!;
                            return CheckboxListTile(
                              value: checked,
                              title: Text(item.label),
                              subtitle: item.subtitle == null
                                  ? null
                                  : Text(item.subtitle!),
                              secondary: item.icon == null
                                  ? null
                                  : Icon(item.icon),
                              onChanged: !item.enabled || (!checked && atLimit)
                                  ? null
                                  : (value) => setState(() {
                                      value == true
                                          ? draft.add(item.value)
                                          : draft.remove(item.value);
                                    }),
                            );
                          },
                        ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(draft),
                    child: Text(doneLabel),
                  ),
                ),
              ],
            ),
          );
          if (ModalRoute.of(context) is DialogRoute) {
            return SizedBox(height: 620, child: content);
          }
          return FractionallySizedBox(
            heightFactor: ResponsiveHelper.of(context).isCompact ? .86 : .7,
            child: content,
          );
        },
      ),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: AppSpacing.xxs),
      InkWell(
        onTap: enabled ? () => _open(context) : null,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: InputDecorator(
          decoration: InputDecoration(
            enabled: enabled,
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          child: selected.isEmpty
              ? Text(
                  searchHint,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              : Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: items
                      .where((item) => selected.contains(item.value))
                      .map((item) => AppChip(label: item.label))
                      .toList(),
                ),
        ),
      ),
    ],
  );
}

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.description,
    this.errorText,
    this.enabled = true,
    this.compact = false,
  });
  final bool value;
  final String label;
  final String? description;
  final String? errorText;
  final ValueChanged<bool>? onChanged;
  final bool enabled;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTouchTarget.minimum),
        child: CheckboxListTile(
          dense: compact,
          visualDensity: compact ? VisualDensity.compact : null,
          value: value,
          onChanged: enabled && onChanged != null
              ? (v) => onChanged!(v ?? false)
              : null,
          title: Text(label),
          subtitle: description == null ? null : Text(description!),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ),
      if (errorText != null)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: Text(
            errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.description,
    this.enabled = true,
  });
  final bool value;
  final String label;
  final String? description;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: enabled ? onChanged : null,
    title: Text(label),
    subtitle: description == null ? null : Text(description!),
    contentPadding: EdgeInsets.zero,
  );
}

class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });
  final List<AppSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (value) {
      if (enabled) onChanged(value);
    },
    child: Column(
      children: items
          .map(
            (item) => RadioListTile<T>(
              value: item.value,
              enabled: enabled && item.enabled,
              title: Text(item.label),
              subtitle: item.subtitle == null ? null : Text(item.subtitle!),
              contentPadding: EdgeInsets.zero,
            ),
          )
          .toList(),
    ),
  );
}

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.enabled = true,
    this.dense = false,
  });
  final List<AppSelectItem<T>> items;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;
  final bool multiSelectionEnabled;
  final bool enabled;
  final bool dense;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final cs = theme.colorScheme;
      final style = (dense
          ? theme.textTheme.labelMedium
          : theme.textTheme.labelLarge)!;
      var widest = 0.0;
      for (final item in items) {
        final painter = TextPainter(
          text: TextSpan(text: item.label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = painter.width + 8 + (item.icon == null ? 0 : 26);
        if (width > widest) widest = width;
        painter.dispose();
      }
      final vertical =
          constraints.hasBoundedWidth &&
          widest * items.length > constraints.maxWidth;
      return SegmentedButton<T>(
        // Flutter 3.44 does not update the render object's isExpanded flag.
        // Recreate it when the axis changes; selection remains controlled here.
        key: ValueKey((vertical, constraints.hasBoundedWidth)),
        direction: vertical ? Axis.vertical : Axis.horizontal,
        expandedInsets: vertical || !constraints.hasBoundedWidth
            ? null
            : EdgeInsets.zero,
        showSelectedIcon: false,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(dense ? 44 : 48, dense ? 44 : 48),
          ),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.xxs,
              vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
            ),
          ),
          textStyle: WidgetStatePropertyAll(style),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.focused)
                  ? cs.primary
                  : cs.outlineVariant,
              width: states.contains(WidgetState.focused) ? 2 : 1,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? cs.primaryContainer
                : cs.surfaceContainerLow,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? cs.onSurface.appOpacity(.38)
                : states.contains(WidgetState.selected)
                ? cs.onPrimaryContainer
                : cs.onSurfaceVariant,
          ),
        ),
        segments: items
            .map(
              (item) => ButtonSegment<T>(
                value: item.value,
                enabled: enabled && item.enabled,
                label: Text(
                  item.label,
                  style: TextStyle(
                    fontWeight: selected.contains(item.value)
                        ? FontWeight.w700
                        : FontWeight.w400,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.labelLarge?.fontFamily,
                  ),
                ),
                icon: item.icon == null ? null : Icon(item.icon),
              ),
            )
            .toList(),
        selected: selected,
        multiSelectionEnabled: multiSelectionEnabled,
        onSelectionChanged: enabled ? onSelectionChanged : null,
      );
    },
  );
}
