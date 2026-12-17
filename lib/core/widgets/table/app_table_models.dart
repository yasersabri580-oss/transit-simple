import 'package:flutter/material.dart';

enum AppTableSortDirection { ascending, descending }

enum AppTableSelectionMode { none, single, multiple, checkbox }

@immutable
class AppTableLabels {
  const AppTableLabels({
    required this.searchHint,
    required this.columns,
    required this.refresh,
    required this.rows,
    required this.ofLabel,
    required this.selected,
    required this.clearSelection,
    required this.resetColumns,
    required this.emptyTitle,
    required this.noResultsTitle,
    required this.noResultsMessage,
    required this.clearQuery,
    required this.errorTitle,
    required this.retry,
    required this.offlineLabel,
    required this.staleTitle,
    required this.staleMessage,
  });

  final String searchHint;
  final String columns;
  final String refresh;
  final String rows;
  final String ofLabel;
  final String selected;
  final String clearSelection;
  final String resetColumns;
  final String emptyTitle;
  final String noResultsTitle;
  final String noResultsMessage;
  final String clearQuery;
  final String errorTitle;
  final String retry;
  final String offlineLabel;
  final String staleTitle;
  final String staleMessage;
}

@immutable
class AppTableSort {
  const AppTableSort({required this.columnId, required this.direction});

  final String columnId;
  final AppTableSortDirection direction;

  AppTableSort copyWith({AppTableSortDirection? direction}) =>
      AppTableSort(columnId: columnId, direction: direction ?? this.direction);

  @override
  bool operator ==(Object other) =>
      other is AppTableSort &&
      other.columnId == columnId &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(columnId, direction);
}

@immutable
class AppTableQuery {
  const AppTableQuery({
    this.page = 1,
    this.pageSize = 20,
    this.search = '',
    this.sorts = const [],
    this.filterIds = const {},
  }) : assert(page > 0),
       assert(pageSize > 0);

  final int page;
  final int pageSize;
  final String search;
  final List<AppTableSort> sorts;
  final Set<String> filterIds;

  int get zeroBasedPage => page - 1;

  AppTableQuery copyWith({
    int? page,
    int? pageSize,
    String? search,
    List<AppTableSort>? sorts,
    Set<String>? filterIds,
  }) => AppTableQuery(
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
    search: search ?? this.search,
    sorts: sorts ?? this.sorts,
    filterIds: filterIds ?? this.filterIds,
  );

  AppTableQuery withSearch(String value) => copyWith(page: 1, search: value);

  AppTableQuery withFilters(Set<String> value) =>
      copyWith(page: 1, filterIds: value);

  AppTableQuery withSorts(List<AppTableSort> value) =>
      copyWith(page: 1, sorts: value);

  AppTableQuery withPageSize(int value, int totalCount) {
    final safeSize = value <= 0 ? 1 : value;
    final firstVisibleIndex = (page - 1) * pageSize;
    final nextPage = (firstVisibleIndex ~/ safeSize) + 1;
    return copyWith(
      pageSize: safeSize,
      page: AppTablePagination.clampPage(nextPage, totalCount, safeSize),
    );
  }

  AppTableQuery clampToTotal(int totalCount) =>
      copyWith(page: AppTablePagination.clampPage(page, totalCount, pageSize));

  @override
  bool operator ==(Object other) =>
      other is AppTableQuery &&
      other.page == page &&
      other.pageSize == pageSize &&
      other.search == search &&
      _listEquals(other.sorts, sorts) &&
      other.filterIds.length == filterIds.length &&
      other.filterIds.containsAll(filterIds);

  @override
  int get hashCode => Object.hash(
    page,
    pageSize,
    search,
    Object.hashAll(sorts),
    Object.hashAllUnordered(filterIds),
  );
}

abstract final class AppTablePagination {
  static int totalPages(int totalCount, int pageSize) {
    if (totalCount <= 0) return 1;
    return (totalCount / (pageSize <= 0 ? 1 : pageSize)).ceil();
  }

  static int clampPage(int page, int totalCount, int pageSize) =>
      page.clamp(1, totalPages(totalCount, pageSize));

  static int fromSyncfusionIndex(int pageIndex) => pageIndex + 1;

  static int toSyncfusionIndex(int page) => page <= 1 ? 0 : page - 1;
}

typedef AppTableCellBuilder<T> = Widget Function(BuildContext context, T row);
typedef AppTableDisplayValue<T> = String Function(BuildContext context, T row);

/// Typed ordering for presentation tables. Never compare numeric display text.
int compareAppTableValues(Object? left, Object? right) {
  if (identical(left, right)) return 0;
  if (left == null) return -1;
  if (right == null) return 1;
  if (left is num && right is num) return left.compareTo(right);
  if (left is BigInt && right is BigInt) return left.compareTo(right);
  if (left is BigInt && right is int) return left.compareTo(BigInt.from(right));
  if (left is int && right is BigInt) return BigInt.from(left).compareTo(right);
  if (left is DateTime && right is DateTime) return left.compareTo(right);
  return left.toString().toLowerCase().compareTo(right.toString().toLowerCase());
}

@immutable
class AppDataColumn<T> {
  const AppDataColumn({
    required this.id,
    required this.label,
    required this.value,
    this.cellBuilder,
    this.displayValue,
    this.headerBuilder,
    this.width = 140,
    this.minWidth = 72,
    this.maxWidth = double.nan,
    this.visible = true,
    this.required = false,
    this.sortable = false,
    this.filterable = false,
    this.resizable = true,
    this.reorderable = true,
    this.alignment = AlignmentDirectional.centerStart,
    this.textDirection,
    this.tooltip,
    this.semanticLabel,
    this.sortValue,
    this.mobilePriority = 0,
    this.showOnMobile = false,
  }) : assert(id != ''),
       assert(width > 0 || width != width),
       assert(minWidth > 0),
       assert(maxWidth >= minWidth || maxWidth != maxWidth);

  final String id;
  final String label;
  final Object? Function(T row) value;
  final AppTableCellBuilder<T>? cellBuilder;
  /// Optional human-readable text, evaluated inside each cell. Raw value
  /// remains available to sorting/filtering and never receives separators.
  final AppTableDisplayValue<T>? displayValue;
  final WidgetBuilder? headerBuilder;

  /// The fixed width, or [double.nan] to participate in fill sizing.
  final double width;
  final double minWidth;
  final double maxWidth;
  final bool visible;
  final bool required;
  final bool sortable;
  final bool filterable;
  final bool resizable;
  final bool reorderable;
  final AlignmentGeometry alignment;
  final TextDirection? textDirection;
  final String? tooltip;
  final String? semanticLabel;
  final Comparable<Object>? Function(T row)? sortValue;
  final int mobilePriority;
  final bool showOnMobile;

  AppDataColumn<T> copyWith({bool? visible, double? width}) => AppDataColumn<T>(
    id: id,
    label: label,
    value: value,
    cellBuilder: cellBuilder,
    displayValue: displayValue,
    headerBuilder: headerBuilder,
    width: width ?? this.width,
    minWidth: minWidth,
    maxWidth: maxWidth,
    visible: required ? true : visible ?? this.visible,
    required: required,
    sortable: sortable,
    filterable: filterable,
    resizable: resizable,
    reorderable: reorderable,
    alignment: alignment,
    textDirection: textDirection,
    tooltip: tooltip,
    semanticLabel: semanticLabel,
    sortValue: sortValue,
    mobilePriority: mobilePriority,
    showOnMobile: showOnMobile,
  );
}

@immutable
class AppTableRowAction<T> {
  const AppTableRowAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.enabled = true,
    this.destructive = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final ValueChanged<T> onPressed;
  final bool enabled;
  final bool destructive;
}

@immutable
class AppTableBulkAction<T> {
  const AppTableBulkAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.destructive = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final ValueChanged<List<T>> onPressed;
  final bool destructive;
}

@immutable
class AppTableSummary {
  const AppTableSummary({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
