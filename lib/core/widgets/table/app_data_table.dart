import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../responsive/responsive_helper.dart';
import '../app_tokens.dart';
import '../app_error_boundary.dart';
import '../compound/app_dialogs.dart';
import '../compound/app_feedback_states.dart';
import '../compound/app_input_fields.dart';
import '../filter_widget.dart';
import '../primitives/app_button.dart';
import '../primitives/app_loading.dart';
import '../primitives/app_surfaces.dart';
import 'app_data_grid_source.dart';
import 'app_table_models.dart';

class AppDataTable<T> extends StatefulWidget {
  const AppDataTable({
    super.key,
    required this.rows,
    required this.rowKey,
    required this.columns,
    required this.query,
    required this.totalCount,
    required this.onQueryChanged,
    required this.labels,
    required this.mobileItemBuilder,
    this.isInitialLoading = false,
    this.isRefreshing = false,
    this.isOffline = false,
    this.isStale = false,
    this.error,
    this.onRefresh,
    this.onRetry,
    this.onClearQuery,
    this.onSearchFilterPressed,
    this.onRowTap,
    this.onRowDoubleTap,
    this.onRowSecondaryTap,
    this.searchFocusNode,
    this.selectionMode = AppTableSelectionMode.none,
    this.onSelectionChanged,
    this.validRowKeys,
    this.selectionRows,
    this.bulkActions = const [],
    this.filterConfig,
    this.filterState,
    this.onFilterChanged,
    this.toolbarActions = const [],
    this.toolbarOppositeActions = const [],
    this.summaries = const [],
    this.enableColumnResizing = true,
    this.enableColumnReordering = false,
    this.preserveColumnWidths = false,
    this.onColumnsChanged,
    this.pageSizes = const [10, 20, 50, 100],
    this.emptyMessage,
    this.initialLoadingRows = 8,
    this.compactFooterBuilder,
    this.compactBodyBuilder,
    this.compactFeedback = false,
    this.compactLayout,
    this.compactItemSpacing,
    this.toolbarFooter,
    this.searchTrailing,
    this.inlineCompactSearchActions = false,
    this.inlineDesktopSearchTrailing = false,
    this.compactFilterResetInSheet = false,
    this.inlineFilters = false,
    this.showToolbar = true,
    this.toolbarSingleRowMinWidth = 800,
  }) : assert(totalCount >= 0),
       assert(initialLoadingRows > 0),
       assert(
         filterConfig == null ||
             (filterState != null && onFilterChanged != null),
       );

  final Widget Function(BuildContext, AppTableQuery, int)? compactFooterBuilder;
  /// Optional compact content override. Existing feedback is provided when
  /// there are no rows; toolbar and pagination remain owned by this table.
  /// Only used by non-selectable compact tables.
  final Widget Function(BuildContext, Widget? feedback)? compactBodyBuilder;
  final bool compactFeedback;
  final bool? compactLayout;

  /// Override the mobile row gap on dense lists without changing other tables.
  final double? compactItemSpacing;
  final Widget? toolbarFooter;
  final Widget? searchTrailing;
  final bool inlineCompactSearchActions;
  final bool inlineDesktopSearchTrailing;
  final bool compactFilterResetInSheet;
  final bool inlineFilters;
  final List<T> rows;
  final Object Function(T row) rowKey;
  final List<AppDataColumn<T>> columns;
  final AppTableQuery query;
  final int totalCount;
  final ValueChanged<AppTableQuery> onQueryChanged;
  final AppTableLabels labels;
  final Widget Function(BuildContext context, T row) mobileItemBuilder;
  final bool isInitialLoading;
  final bool isRefreshing;
  final bool isOffline;
  final bool isStale;
  final Object? error;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onRetry;
  final VoidCallback? onClearQuery;
  final VoidCallback? onSearchFilterPressed;
  final ValueChanged<T>? onRowTap;
  final ValueChanged<T>? onRowDoubleTap;
  final void Function(T row, Offset globalPosition)? onRowSecondaryTap;
  final FocusNode? searchFocusNode;
  final AppTableSelectionMode selectionMode;
  final ValueChanged<List<T>>? onSelectionChanged;
  final Set<Object>? validRowKeys;

  /// All loaded rows from which selected keys can be resolved across pages.
  final List<T>? selectionRows;
  final List<AppTableBulkAction<T>> bulkActions;
  final FilterConfig? filterConfig;
  final FilterState? filterState;
  final ValueChanged<FilterState>? onFilterChanged;
  final List<Widget> toolbarActions;
  final List<Widget> toolbarOppositeActions;
  final List<AppTableSummary> summaries;
  final bool enableColumnResizing;
  final bool enableColumnReordering;
  /// Keep user-selected widths instead of compressing a wide desktop grid.
  final bool preserveColumnWidths;
  final ValueChanged<List<AppDataColumn<T>>>? onColumnsChanged;
  final List<int> pageSizes;
  final bool showToolbar;

  /// Allows a dense embedded workspace to keep search and actions on one row.
  final double toolbarSingleRowMinWidth;
  final String? emptyMessage;
  final int initialLoadingRows;

  @override
  State<AppDataTable<T>> createState() => _AppDataTableState<T>();
}

class _AppDataTableState<T> extends State<AppDataTable<T>> {
  late AppDataGridSource<T> _source;
  late List<AppDataColumn<T>> _columns;
  final DataGridController _controller = DataGridController();
  final Set<Object> _selectedKeys = {};

  List<AppDataColumn<T>> get _visibleColumns =>
      _columns.where((column) => column.visible).toList();

  @override
  void initState() {
    super.initState();
    _columns = _validatedColumns(widget.columns);
    _validateRowKeys(widget.rows);
    _source = AppDataGridSource<T>(rows: widget.rows, columns: _columns);
  }

  @override
  void didUpdateWidget(covariant AppDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columns != widget.columns) {
      _columns = _mergeColumnState(widget.columns, _columns);
    }
    _validateRowKeys(widget.rows);
    final validKeys =
        widget.validRowKeys ??
        (widget.selectionRows ?? widget.rows).map(widget.rowKey).toSet();
    _selectedKeys.retainAll(validKeys);
    _source.update(rows: widget.rows, columns: _columns);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSelection());
  }

  @override
  void dispose() {
    _controller.dispose();
    _source.dispose();
    super.dispose();
  }

  List<AppDataColumn<T>> _validatedColumns(List<AppDataColumn<T>> columns) {
    final ids = <String>{};
    for (final column in columns) {
      if (!ids.add(column.id)) {
        throw ArgumentError.value(column.id, 'columns', 'Duplicate column id');
      }
    }
    return [
      for (final column in columns)
        column.required && !column.visible
            ? column.copyWith(visible: true)
            : column,
    ];
  }

  void _validateRowKeys(List<T> rows) {
    final keys = <Object>{};
    for (final row in rows) {
      final key = widget.rowKey(row);
      if (!keys.add(key)) {
        throw ArgumentError.value(key, 'rows', 'Duplicate row key');
      }
    }
  }

  List<AppDataColumn<T>> _mergeColumnState(
    List<AppDataColumn<T>> incoming,
    List<AppDataColumn<T>> current,
  ) {
    final byId = {for (final column in current) column.id: column};
    final incomingById = {for (final column in incoming) column.id: column};
    final ordered = widget.enableColumnReordering
        ? [
            for (final previous in current)
              if (incomingById[previous.id] case final column?) column,
            for (final column in incoming)
              if (!byId.containsKey(column.id)) column,
          ]
        : incoming;
    return _validatedColumns([
      for (final column in ordered)
        if (byId[column.id] case final previous?)
          column.copyWith(
            visible: column.required ? true : previous.visible,
            width: previous.width,
          )
        else
          column,
    ]);
  }

  void _restoreSelection() {
    if (!mounted || widget.selectionMode == AppTableSelectionMode.none) return;
    _controller.selectedRows = [
      for (final row in _source.rows)
        if (_source.rowFor(row) case final item?)
          if (_selectedKeys.contains(widget.rowKey(item))) row,
    ];
  }

  void _selectionChanged(
    List<DataGridRow> addedRows,
    List<DataGridRow> removedRows,
  ) {
    if (widget.selectionMode == AppTableSelectionMode.multiple) return;
    for (final row in removedRows) {
      final item = _source.rowFor(row);
      if (item != null) _selectedKeys.remove(widget.rowKey(item));
    }
    if (widget.selectionMode == AppTableSelectionMode.single) {
      _selectedKeys.clear();
    }
    for (final row in addedRows) {
      final item = _source.rowFor(row);
      if (item != null) _selectedKeys.add(widget.rowKey(item));
    }
    setState(() {});
    widget.onSelectionChanged?.call(_selectedRows());
  }

  List<T> _selectedRows() => [
    for (final row in widget.selectionRows ?? widget.rows)
      if (_selectedKeys.contains(widget.rowKey(row))) row,
  ];

  void _toggleSelection(T item) {
    if (widget.selectionMode == AppTableSelectionMode.none) return;
    setState(() {
      final key = widget.rowKey(item);
      if (!_selectedKeys.remove(key)) _selectedKeys.add(key);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSelection());
    widget.onSelectionChanged?.call(_selectedRows());
  }

  void _clearSelection() {
    _selectedKeys.clear();
    _controller.selectedRows = const [];
    setState(() {});
    widget.onSelectionChanged?.call(const []);
  }

  void _toggleSort(AppDataColumn<T> column) {
    if (!column.sortable) return;
    final current = widget.query.sorts
        .where((sort) => sort.columnId == column.id)
        .firstOrNull;
    final next = current == null
        ? AppTableSort(
            columnId: column.id,
            direction: AppTableSortDirection.ascending,
          )
        : current.direction == AppTableSortDirection.ascending
        ? AppTableSort(
            columnId: column.id,
            direction: AppTableSortDirection.descending,
          )
        : null;
    widget.onQueryChanged(widget.query.withSorts(next == null ? [] : [next]));
  }

  bool _compact(BuildContext context) =>
      widget.compactLayout ?? ResponsiveHelper.of(context).isCompact;

  @override
  Widget build(BuildContext context) {
    final hasRows = widget.rows.isNotEmpty;
    return PopScope<Object?>(
      canPop: _selectedKeys.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedKeys.isNotEmpty) _clearSelection();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showToolbar)
            AppTableToolbar<T>(
              compactLayout: widget.compactLayout,
              query: widget.query,
              labels: widget.labels,
              onSearchChanged: (value) =>
                  widget.onQueryChanged(widget.query.withSearch(value)),
              onSearchFilterPressed: widget.onSearchFilterPressed,
              isRefreshing: widget.isRefreshing,
              onRefresh: widget.onRefresh,
              onColumns: _showColumnPicker,
              filterConfig: widget.filterConfig,
              filterState: widget.filterState,
              onFilterChanged: widget.onFilterChanged,
              actions: widget.toolbarActions,
              oppositeActions: widget.toolbarOppositeActions,
              footer: widget.toolbarFooter,
              searchTrailing: widget.searchTrailing,
              inlineCompactSearchActions: widget.inlineCompactSearchActions,
              inlineDesktopSearchTrailing: widget.inlineDesktopSearchTrailing,
              compactFilterResetInSheet: widget.compactFilterResetInSheet,
              searchFocusNode: widget.searchFocusNode,
              inlineFilters: widget.inlineFilters,
              singleRowMinWidth: widget.toolbarSingleRowMinWidth,
            ),
          if (widget.isOffline && hasRows && !widget.compactFeedback)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: AppOfflineIndicator(
                label: widget.labels.offlineLabel,
                actionLabel: widget.onRetry == null
                    ? null
                    : widget.labels.retry,
                onAction: widget.onRetry,
              ),
            ),
          if ((widget.isStale || widget.error != null) &&
              hasRows &&
              widget.compactFeedback)
            TextButton.icon(
              onPressed: widget.onRetry,
              icon: const Icon(Icons.sync_problem_outlined, size: 18),
              label: Text(
                widget.labels.staleMessage,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if ((widget.isStale || widget.error != null) &&
              hasRows &&
              !widget.compactFeedback)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: AppAlertCard(
                title: widget.isStale
                    ? widget.labels.staleTitle
                    : widget.labels.errorTitle,
                message: widget.labels.staleMessage,
                icon: Icons.sync_problem_outlined,
                danger: widget.error != null,
                action: widget.onRetry == null
                    ? null
                    : AppButton(
                        label: widget.labels.retry,
                        variant: AppButtonVariant.text,
                        onPressed: widget.onRetry,
                      ),
              ),
            ),
          if (_selectedKeys.isNotEmpty)
            _SelectionBar<T>(
              count: _selectedKeys.length,
              labels: widget.labels,
              rows: _selectedRows(),
              actions: widget.bulkActions,
              onClear: _clearSelection,
            ),
          if (widget.summaries.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final summary in widget.summaries)
                    Chip(
                      avatar: summary.icon == null ? null : Icon(summary.icon),
                      label: Text('${summary.label}: ${summary.value}'),
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(child: _buildBody(context)),
          if (_compact(context) && widget.compactFooterBuilder != null)
            widget.compactFooterBuilder!(
              context,
              widget.query,
              widget.totalCount,
            )
          else if (hasRows || (widget.totalCount > 0 &&
              !widget.isInitialLoading && widget.error == null))
            AppTablePaginationFooter(
              query: widget.query,
              totalCount: widget.totalCount,
              labels: widget.labels,
              pageSizes: widget.pageSizes,
              onQueryChanged: widget.onQueryChanged,
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final compactBuilder = widget.compactBodyBuilder;
    if (_compact(context) &&
        widget.selectionMode == AppTableSelectionMode.none &&
        compactBuilder != null) {
      return compactBuilder(
        context,
        widget.rows.isEmpty ? _buildDefaultBody(context) : null,
      );
    }
    return _buildDefaultBody(context);
  }

  Widget _buildDefaultBody(BuildContext context) {
    if (widget.isInitialLoading && widget.rows.isEmpty) {
      return ListView.builder(
        itemCount: widget.initialLoadingRows,
        itemBuilder: (_, __) =>
            AppSkeletonTableRow(columns: math.max(1, _visibleColumns.length)),
      );
    }
    if (widget.error != null && widget.rows.isEmpty) {
      return AppErrorState(
        title: widget.labels.errorTitle,
        retryLabel: widget.labels.retry,
        onRetry: widget.onRetry,
      );
    }
    if (widget.rows.isEmpty) {
      final queried =
          widget.query.search.trim().isNotEmpty ||
          widget.query.filterIds.isNotEmpty ||
          (widget.filterState?.isEmpty == false);
      return AppEmptyState(
        icon: queried ? Icons.search_off_outlined : Icons.people_outline,
        title: queried
            ? widget.labels.noResultsTitle
            : widget.labels.emptyTitle,
        message: queried ? widget.labels.noResultsMessage : widget.emptyMessage,
        actionLabel: queried ? widget.labels.clearQuery : null,
        onAction: queried ? widget.onClearQuery : null,
      );
    }
    final design = AppDesignTheme.of(context);
    if (_compact(context)) {
      final list = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: widget.rows.length,
        separatorBuilder: (_, _) =>
            SizedBox(height: widget.compactItemSpacing ?? design.cardSpacing),
        itemBuilder: (context, index) {
          final row = widget.rows[index];
          final selecting =
              widget.selectionMode == AppTableSelectionMode.multiple;
          final selected = _selectedKeys.contains(widget.rowKey(row));
          return KeyedSubtree(
            key: ValueKey(widget.rowKey(row)),
            child: Semantics(
              selected: selected,
              child: GestureDetector(
                onLongPress: selecting ? () => _toggleSelection(row) : null,
                child: selected || (selecting && _selectedKeys.isNotEmpty)
                    ? InkWell(
                        onTap: () => _toggleSelection(row),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium,
                            ),
                          ),
                          child: AbsorbPointer(
                            child: widget.mobileItemBuilder(context, row),
                          ),
                        ),
                      )
                    : widget.mobileItemBuilder(context, row),
              ),
            ),
          );
        },
      );
      return widget.onRefresh == null
          ? list
          : RefreshIndicator(onRefresh: widget.onRefresh!, child: list);
    }
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildGrid(context, design, constraints.maxWidth),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    AppDesignTheme design,
    double availableWidth,
  ) {
    final cs = Theme.of(context).colorScheme;
    final desktop = ResponsiveHelper.of(context).isExpanded;
    final visible = _visibleColumns;
    final fit = desktop && !widget.preserveColumnWidths
        ? _columnCompression(visible, availableWidth) : 0.0;
    final textScale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );
    final rowHeight = (design.config.controlHeight + 1) * textScale;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: design.controlRadius,
      ),
      child: ClipRRect(
        borderRadius: design.controlRadius,
        child: Stack(
          children: [
            SfDataGrid(
              source: _source,
              controller: _controller,
              columns: [
                for (final column in visible)
                  _gridColumn(
                    column,
                    column.width.isNaN || !column.resizable
                        ? column.width
                        : column.width -
                              math.max(0.0, column.width - column.minWidth) *
                                  fit,
                  ),
              ],
              columnWidthMode: ColumnWidthMode.fill,
              isScrollbarAlwaysShown: desktop,
              footerFrozenColumnsCount:
                  desktop && visible.length > 1 && visible.last.id == 'actions'
                  ? 1
                  : 0,
              rowHeight: rowHeight,
              headerRowHeight: rowHeight,
              gridLinesVisibility: design.config.rows == DesignRows.separated
                  ? GridLinesVisibility.both
                  : GridLinesVisibility.horizontal,

              headerGridLinesVisibility: GridLinesVisibility.horizontal,
              navigationMode: GridNavigationMode.cell,
              selectionMode: switch (widget.selectionMode) {
                AppTableSelectionMode.none => SelectionMode.none,
                AppTableSelectionMode.single => SelectionMode.single,
                AppTableSelectionMode.multiple =>
                  _selectedKeys.isEmpty
                      ? SelectionMode.none
                      : SelectionMode.multiple,
                _ => SelectionMode.multiple,
              },
              showCheckboxColumn:
                  widget.selectionMode == AppTableSelectionMode.checkbox,
              onSelectionChanged: _selectionChanged,
              onCellLongPress: (details) {
                final index = details.rowColumnIndex.rowIndex - 1;
                if (widget.selectionMode == AppTableSelectionMode.multiple &&
                    index >= 0 &&
                    index < widget.rows.length) {
                  _toggleSelection(widget.rows[index]);
                }
              },
              onCellSecondaryTap: (details) {
                final index = details.rowColumnIndex.rowIndex - 1;
                if (widget.selectionMode == AppTableSelectionMode.multiple &&
                    index >= 0 &&
                    index < widget.rows.length) {
                  _toggleSelection(widget.rows[index]);
                } else if (index >= 0 && index < widget.rows.length) {
                  widget.onRowSecondaryTap?.call(
                    widget.rows[index],
                    details.globalPosition,
                  );
                }
              },
              onCellDoubleTap: widget.onRowDoubleTap == null
                  ? null
                  : (details) {
                      final index = details.rowColumnIndex.rowIndex - 1;
                      if (index >= 0 &&
                          index < widget.rows.length &&
                          details.column.columnName != 'actions') {
                        widget.onRowDoubleTap?.call(widget.rows[index]);
                      }
                    },
              onCellTap: (details) {
                final index = details.rowColumnIndex.rowIndex - 1;
                if (index >= 0 && index < widget.rows.length) {
                  if (widget.selectionMode == AppTableSelectionMode.multiple &&
                      _selectedKeys.isNotEmpty) {
                    _toggleSelection(widget.rows[index]);
                  } else {
                    widget.onRowTap?.call(widget.rows[index]);
                  }
                }
              },
              allowColumnsResizing: widget.enableColumnResizing,
              onColumnResizeUpdate: (details) {
                final index = _columns.indexWhere(
                  (column) => column.id == details.column.columnName,
                );
                if (index < 0 || !_columns[index].resizable) return false;
                final column = _columns[index];
                final maxWidth = column.maxWidth.isNaN
                    ? double.infinity
                    : column.maxWidth;
                setState(() {
                  _columns[index] = column.copyWith(
                    width: details.width.clamp(column.minWidth, maxWidth),
                  );
                });
                _notifyColumnsChanged();
                return true;
              },
              allowColumnsDragging: widget.enableColumnReordering,
              onColumnDragging: (details) {
                if (details.action != DataGridColumnDragAction.dropped ||
                    details.to == null) {
                  return true;
                }
                final visible = _visibleColumns;
                if (details.from >= visible.length ||
                    details.to! >= visible.length) {
                  return false;
                }
                final moving = visible[details.from];
                if (!moving.reorderable) return false;
                final from = _columns.indexOf(moving);
                final target = _columns.indexOf(visible[details.to!]);
                setState(() {
                  final column = _columns.removeAt(from);
                  _columns.insert(target, column);
                  _source.update(rows: widget.rows, columns: _columns);
                });
                _notifyColumnsChanged();
                return true;
              },
            ),
            if (widget.isRefreshing)
              const PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        ),
      ),
    );
  }

  double _columnCompression(
    List<AppDataColumn<T>> columns,
    double availableWidth,
  ) {
    var preferredWidth = widget.selectionMode == AppTableSelectionMode.checkbox
        ? const DataGridCheckboxColumnSettings().width
        : 0.0;
    var compressibleWidth = 0.0;
    for (final column in columns) {
      final preferred = column.width.isNaN
          ? column.minWidth
          : math.max(column.minWidth, column.width);
      preferredWidth += preferred;
      if (column.resizable) compressibleWidth += preferred - column.minWidth;
    }
    if (compressibleWidth == 0.0) return 0.0;
    return ((preferredWidth - availableWidth) / compressibleWidth).clamp(0, 1);
  }

  GridColumn _gridColumn(AppDataColumn<T> column, double width) => GridColumn(
    columnName: column.id,
    width: width,
    minimumWidth: column.minWidth,
    maximumWidth: column.maxWidth,
    label: InkWell(
      onTap: column.sortable ? () => _toggleSort(column) : null,
      child: Tooltip(
        message: column.tooltip ?? column.label,
        child: Container(
          alignment: column.alignment,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child:
                    column.headerBuilder?.call(context) ??
                    Text(
                      column.label,
                      overflow: TextOverflow.ellipsis,
                      style:
                          Theme.of(context).dataTableTheme.headingTextStyle ??
                          Theme.of(context).textTheme.labelLarge,
                    ),
              ),
              if (widget.query.sorts
                      .where((sort) => sort.columnId == column.id)
                      .firstOrNull
                  case final sort?) ...[
                const SizedBox(width: AppSpacing.xxs),
                Icon(
                  sort.direction == AppTableSortDirection.ascending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _showColumnPicker() async {
    var draft = [..._columns];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AppDialog(
          title: widget.labels.columns,
          content: SizedBox(
            width: 360,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (var i = 0; i < draft.length; i++)
                  CheckboxListTile(
                    value: draft[i].visible,
                    title: Text(draft[i].label),
                    enabled: !draft[i].required,
                    onChanged: draft[i].required
                        ? null
                        : (value) => setDialogState(() {
                            draft[i] = draft[i].copyWith(
                              visible: value ?? false,
                            );
                          }),
                  ),
              ],
            ),
          ),
          actions: [
            AppButton(
              label: widget.labels.resetColumns,
              variant: AppButtonVariant.text,
              onPressed: () => setDialogState(() {
                draft = _validatedColumns(widget.columns);
              }),
            ),
            AppButton(
              label: widget.labels.columns,
              onPressed: () {
                setState(() {
                  _columns = draft;
                  _source.update(rows: widget.rows, columns: _columns);
                });
                _notifyColumnsChanged();
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _notifyColumnsChanged() =>
      widget.onColumnsChanged?.call(List.unmodifiable(_columns));
}

class AppTableToolbar<T> extends StatelessWidget {
  const AppTableToolbar({
    super.key,
    required this.query,
    required this.labels,
    required this.onSearchChanged,
    required this.isRefreshing,
    required this.onColumns,
    this.onRefresh,
    this.onSearchFilterPressed,
    this.filterConfig,
    this.filterState,
    this.onFilterChanged,
    this.actions = const [],
    this.oppositeActions = const [],
    this.footer,
    this.searchTrailing,
    this.inlineCompactSearchActions = false,
    this.inlineDesktopSearchTrailing = false,
    this.compactFilterResetInSheet = false,
    this.searchFocusNode,
    this.inlineFilters = false,
    this.singleRowMinWidth = 800,
    this.compactLayout,
  });

  final AppTableQuery query;
  final AppTableLabels labels;
  final ValueChanged<String> onSearchChanged;
  final bool isRefreshing;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onSearchFilterPressed;
  final VoidCallback onColumns;
  final FilterConfig? filterConfig;
  final FilterState? filterState;
  final ValueChanged<FilterState>? onFilterChanged;
  final List<Widget> actions;
  final List<Widget> oppositeActions;
  final Widget? footer;
  final Widget? searchTrailing;
  final bool inlineCompactSearchActions;
  final bool inlineDesktopSearchTrailing;
  final bool compactFilterResetInSheet;
  final FocusNode? searchFocusNode;
  final bool inlineFilters;
  final double singleRowMinWidth;
  final bool? compactLayout;

  @override
  Widget build(BuildContext context) {
    final compact = compactLayout ?? ResponsiveHelper.of(context).isCompact;
    Future<void> openCompactFilters() async {
      if (onSearchFilterPressed != null) {
        onSearchFilterPressed!();
        return;
      }
      if (filterConfig == null ||
          filterState == null ||
          onFilterChanged == null) {
        return;
      }
      final result = await showModalBottomSheet<FilterState>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => FilterBottomSheet(
          config: filterConfig!,
          initialState: filterState!,
        ),
      );
      if (result != null) onFilterChanged!(result);
    }

    final search = AppSearchField(
      hint: labels.searchHint,
      focusNode: searchFocusNode,
      initialValue: query.search,
      compact: true,
      onChanged: onSearchChanged,
      onFilterPressed:
          compact &&
              compactLayout == null &&
              (onSearchFilterPressed != null || filterConfig != null)
          ? openCompactFilters
          : null,
    );
    final buttons = <Widget>[
      ...actions,
      if (!compact)
        AppIconButton(
          icon: Icons.view_column_outlined,
          tooltip: labels.columns,
          onPressed: onColumns,
        ),
    ];
    final refreshButton = onRefresh == null
        ? null
        : AppIconButton(
            icon: Icons.refresh,
            tooltip: labels.refresh,
            loading: isRefreshing,
            onPressed: () => onRefresh?.call(),
          );
    final content = Column(
      children: [
        if (compact) ...[
          if (compactLayout == true)
            Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(child: search),
                if (inlineCompactSearchActions && searchTrailing != null)
                  searchTrailing!,
                if (filterConfig != null)
                  FilterIconButton(
                    count: filterState?.activeCount ?? 0,
                    onTap: openCompactFilters,
                    theme: Theme.of(context),
                  ),
              ],
            )
          else if (searchTrailing == null)
            search
          else
            Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(child: search),
                searchTrailing!,
              ],
            ),
          if (compactLayout == true &&
              ((!compactFilterResetInSheet && filterState?.isEmpty == false) ||
                  (!inlineCompactSearchActions && searchTrailing != null)))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                spacing: AppSpacing.xs,
                children: [
                  if (!compactFilterResetInSheet &&
                      filterConfig != null &&
                      filterState?.isEmpty == false &&
                      onFilterChanged != null)
                    AppIconButton(
                      icon: Icons.filter_alt_off_outlined,
                      tooltip: filterConfig!.resetLabel,
                      onPressed: () => onFilterChanged!(filterState!.cleared),
                    ),
                  const Spacer(),
                  if (!inlineCompactSearchActions) ?searchTrailing,
                ],
              ),
            ),
          if (buttons.isNotEmpty) const SizedBox(height: AppSpacing.xs),
          if (buttons.isNotEmpty) Row(children: [const Spacer(), ...buttons]),
        ] else
          LayoutBuilder(
            builder: (context, constraints) {
              final filters = filterConfig == null
                  ? null
                  : FilterBar(
                      config: filterConfig!,
                      state: filterState!,
                      onChanged: onFilterChanged!,
                    );
              final controls = <Widget>[
                if (refreshButton != null) refreshButton,
                ...buttons,
                ...oppositeActions,
              ];
              final width = constraints.maxWidth;
              final singleRow =
                  width >= singleRowMinWidth &&
                  controls.length <= 5 &&
                  (searchTrailing == null || inlineDesktopSearchTrailing);
              final searchRow = inlineDesktopSearchTrailing && searchTrailing != null
                  ? Row(
                      spacing: AppSpacing.xs,
                      children: [Expanded(child: search), searchTrailing!],
                    )
                  : search;
              final searchWidth = math.min(280.0, width * .34);
              final filterWidth = math.min(210.0, width * .25);
              final actionGroup = Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: controls,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  if (singleRow)
                    Row(
                      children: [
                        SizedBox(width: searchWidth, child: searchRow),
                        if (inlineFilters && filters != null) ...[
                          const SizedBox(width: AppSpacing.xs),
                          SizedBox(width: filterWidth, child: filters),
                        ],
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: actionGroup,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    if (inlineFilters && filters != null && width >= 360)
                      Row(
                        children: [
                          Expanded(flex: 3, child: searchRow),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(flex: 2, child: filters),
                        ],
                      )
                    else ...[
                      SizedBox(width: width, child: searchRow),
                      if (inlineFilters && filters != null)
                        SizedBox(width: width, child: filters),
                    ],
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [if (!inlineDesktopSearchTrailing) ?searchTrailing, ...controls],
                    ),
                  ],
                  if (!inlineFilters && filters != null) filters,
                ],
              );
            },
          ),
        if (footer != null) footer!,
      ],
    );
    return compact
        ? content
        : AppPanel(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: content,
          );
  }
}

/// Non-modal detail workspace; the list stays mounted as selection changes.
class AppTableDetailWorkspace extends StatelessWidget {
  const AppTableDetailWorkspace({super.key, required this.child, this.detail});

  final Widget child;
  final Widget? detail;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail != null) ...[
          SizedBox(
            key: const ValueKey('app-table-left-detail'),
            width: math.min(380.0, constraints.maxWidth * .38),
            child: AppErrorBoundary(
              builder: (_) => AppPanel(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: detail!,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(key: const ValueKey('app-table-workspace-list'), child: child),
      ],
    ),
  );
}

/// Controlled pagination for already-paged rows. The parent query is the
/// sole owner of page index and size; the grid must never page them again.
class AppTablePaginationFooter extends StatelessWidget {
  const AppTablePaginationFooter({
    super.key,
    required this.query,
    required this.totalCount,
    required this.labels,
    required this.pageSizes,
    required this.onQueryChanged,
  });

  final AppTableQuery query;
  final int totalCount;
  final AppTableLabels labels;
  final List<int> pageSizes;
  final ValueChanged<AppTableQuery> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final current = query.clampToTotal(totalCount);
    final pageCount = AppTablePagination.totalPages(totalCount, current.pageSize);
    final first = totalCount == 0 ? 0 : current.zeroBasedPage * current.pageSize + 1;
    final last = math.min(current.page * current.pageSize, totalCount);
    final sizes = {...pageSizes, current.pageSize}.toList()..sort();
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final language = Localizations.localeOf(context).languageCode;
    String tr(String en, String fa, String ps) => switch (language) {
      'fa' => fa,
      'ps' || 'pa' => ps,
      _ => en,
    };
    void go(int page) {
      final next = AppTablePagination.clampPage(page, totalCount, current.pageSize);
      if (next != query.page) onQueryChanged(current.copyWith(page: next));
    }

    Widget arrow(String id, String tooltip, IconData icon, int target, bool enabled) =>
        IconButton(
          key: ValueKey('app-table-page-$id'),
          tooltip: tooltip,
          onPressed: enabled ? () => go(target) : null,
          // Direction was resolved above; avoid a second automatic RTL flip.
          icon: Icon(icon, textDirection: TextDirection.ltr),
        );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          Text('$first–$last ${labels.ofLabel} $totalCount'),
          if (pageSizes.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${labels.rows}: '),
                DropdownButton<int>(
                  key: const ValueKey('app-table-page-size'),
                  value: current.pageSize,
                  items: [
                    for (final size in sizes)
                      DropdownMenuItem(value: size, child: Text('$size')),
                  ],
                  onChanged: (size) {
                    if (size != null && size != current.pageSize) {
                      onQueryChanged(current.withPageSize(size, totalCount));
                    }
                  },
                ),
              ],
            ),
          if (pageCount > 1)
            LayoutBuilder(
              builder: (context, constraints) {
                // Keep all navigation available even with the inspector open.
                final count = math.min(pageCount,
                    constraints.maxWidth >= 420 ? 5 : 3);
                final start = (current.page - count ~/ 2)
                    .clamp(1, pageCount - count + 1);
                return Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xxs,
                  children: [
                    arrow('first', tr('First page', 'صفحه اول', 'لومړۍ پاڼه'),
                      rtl ? Icons.last_page : Icons.first_page,
                      1, current.page > 1),
                    arrow('previous', tr('Previous page', 'صفحه قبل', 'مخکینۍ پاڼه'),
                      rtl ? Icons.chevron_right : Icons.chevron_left,
                      current.page - 1, current.page > 1),
                    for (var page = start; page < start + count; page++)
                      Semantics(
                        selected: page == current.page,
                        child: TextButton(
                          key: ValueKey('app-table-page-$page'),
                          onPressed: () => go(page),
                          style: TextButton.styleFrom(
                            minimumSize: const Size.square(AppTouchTarget.minimum),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            shape: const CircleBorder(),
                            backgroundColor: page == current.page
                                ? theme.colorScheme.primaryContainer : null,
                            foregroundColor: page == current.page
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurface,
                          ),
                          child: Text('$page'),
                        ),
                      ),
                    arrow('next', tr('Next page', 'صفحه بعد', 'بله پاڼه'),
                      rtl ? Icons.chevron_left : Icons.chevron_right,
                      current.page + 1, current.page < pageCount),
                    arrow('last', tr('Last page', 'صفحه آخر', 'وروستۍ پاڼه'),
                      rtl ? Icons.first_page : Icons.last_page,
                      pageCount, current.page < pageCount),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SelectionBar<T> extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.labels,
    required this.rows,
    required this.actions,
    required this.onClear,
  });

  final int count;
  final AppTableLabels labels;
  final List<T> rows;
  final List<AppTableBulkAction<T>> actions;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: AppPanel(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text('$count ${labels.selected}')),
          for (final action in actions)
            AppButton(
              label: action.label,
              icon: action.icon,
              size: AppButtonSize.compact,
              variant: action.destructive
                  ? AppButtonVariant.danger
                  : AppButtonVariant.text,
              onPressed: () => action.onPressed(rows),
            ),
          AppIconButton(
            icon: Icons.close,
            tooltip: labels.clearSelection,
            onPressed: onClear,
          ),
        ],
      ),
    ),
  );
}

class AppTableRowActions<T> extends StatelessWidget {
  const AppTableRowActions({
    super.key,
    required this.row,
    required this.actions,
    required this.tooltip,
  });

  final T row;
  final List<AppTableRowAction<T>> actions;
  final String tooltip;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: tooltip,
    onSelected: (id) {
      final action = actions.where((item) => item.id == id).firstOrNull;
      if (action != null && action.enabled) action.onPressed(row);
    },
    itemBuilder: (_) => [
      for (final action in actions)
        PopupMenuItem<String>(
          value: action.id,
          enabled: action.enabled,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              action.icon,
              color: action.destructive
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
            title: Text(action.label),
          ),
        ),
    ],
  );
}
