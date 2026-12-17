import 'package:transit/core/notifications/notification_menu_icon.dart';
import 'package:flutter/material.dart';
import 'package:nova_drawer/nova_drawer.dart';
import 'package:transit/core/responsive/responsive_helper.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/core/shell/mobile_shell.dart';
import 'package:transit/core/widgets/app_tokens.dart';
import 'package:transit/core/widgets/compound/app_dialogs.dart';
import 'package:transit/core/widgets/compound/app_feedback_states.dart';
import 'package:transit/core/widgets/compound/app_toast.dart';
import 'package:transit/core/widgets/compound/app_utility.dart';
import 'package:transit/core/widgets/filter_widget.dart';
import 'package:transit/core/widgets/primitives/app_button.dart';
import 'package:transit/core/widgets/primitives/app_indicators.dart';
import 'package:transit/core/widgets/primitives/app_scaffold.dart';
import 'package:transit/core/widgets/primitives/app_surfaces.dart';
import 'package:transit/core/widgets/table/app_data_table.dart';
import 'package:transit/core/widgets/table/app_table_models.dart';

@immutable
class AppCrudWorkspaceLabels {
  const AppCrudWorkspaceLabels({
    required this.add,
    required this.edit,
    required this.view,
    required this.delete,
    required this.cancel,
    required this.close,
    required this.actions,
    required this.details,
    required this.primary,
    required this.description,
    required this.reference,
    required this.status,
    required this.selectRecord,
    required this.selectRecordMessage,
    required this.requiredDataTitle,
    required this.deleteTitle,
    required this.deleteMessage,
    required this.total,
    required this.filterApply,
    required this.filterReset,
    required this.table,
  });

  final String add;
  final String edit;
  final String view;
  final String delete;
  final String cancel;
  final String close;
  final String actions;
  final String details;
  final String primary;
  final String description;
  final String reference;
  final String status;
  final String selectRecord;
  final String selectRecordMessage;
  final String requiredDataTitle;
  final String deleteTitle;
  final String Function(String name) deleteMessage;
  final String total;
  final String filterApply;
  final String filterReset;
  final AppTableLabels table;
}

Future<void> showAppCrudDetailsSheet(
  BuildContext context, {
  required String title,
  required String? subtitle,
  required Widget body,
  required Widget actions,
}) async {
  await AppBottomSheet.show<void>(
    context,
    title: title,
    subtitle: subtitle,
    expand: false,
    body: body,
    actions: actions,
  );
}

/// Adaptive CRUD surface for the connected freight modules.
///
/// Query and selection are deliberately supplied by the feature Bloc. This
/// widget only renders that state and adapts it to cards, tablet shell, or a
/// dense desktop grid.
class AppCrudWorkspace<T> extends StatefulWidget {
  const AppCrudWorkspace({
    super.key,
    required this.title,
    required this.description,
    required this.labels,
    required this.drawerController,
    required this.items,
    required this.selectedItem,
    required this.query,
    required this.onQueryChanged,
    required this.rowKey,
    required this.isLoading,
    required this.itemsLoaded,
    required this.isRefreshing,
    required this.isOffline,
    required this.saving,
    required this.matches,
    required this.titleOf,
    required this.subtitleOf,
    required this.metaOf,
    required this.statusOf,
    required this.statusLabelOf,
    required this.detailsBuilder,
    required this.onRefresh,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
    required this.onSelect,
    this.error,
    this.refreshError,
    this.dependencyMessage,
    this.canDelete,
    this.allowCreate = true,
    this.allowEdit = true,
    this.allowDelete = true,
    this.onDeleteRequested,
    this.onDeleteSelected,
    this.statusOptions = const [],
    this.icon = Icons.inventory_2_outlined,
    this.mobileCardBuilder,
    this.detailsActionsBuilder,
    this.desktopDetailsActionsBuilder,
    this.showDetailsSubtitle = true,
    this.defaultComparator,
    this.referenceSortValue,
    this.toolbarActions = const [],
    this.listControls,
    this.mobileAddInHeader = true,
    this.desktopCompactHeader = false,
    this.searchTrailing,
    this.extraColumns = const [],
    this.compactTableToolbar = false,
    this.customerOptions = const [],
    this.customerLabel,
    this.customerMatches,
    this.extraFilter,
    this.extraFilterMatches,
    this.mobileStatusBuilder,
    this.filteredReportLabel,
    this.onFilteredReport,
  });

  final String title;
  final String description;
  final AppCrudWorkspaceLabels labels;
  final NovaDrawerController? drawerController;
  final List<T> items;
  final T? selectedItem;
  final AppTableQuery query;
  final ValueChanged<AppTableQuery> onQueryChanged;
  final Object Function(T item) rowKey;
  final bool isLoading;
  final bool itemsLoaded;
  final bool isRefreshing;
  final bool isOffline;
  final bool saving;
  final Object? error;
  final Object? refreshError;
  final String? dependencyMessage;
  final bool Function(T item, String query) matches;
  final String Function(T item) titleOf;
  final String Function(T item) subtitleOf;
  final String Function(T item) metaOf;
  final String Function(T item) statusOf;
  final String Function(String status) statusLabelOf;
  final List<String> statusOptions;
  final Widget Function(BuildContext context, T item) detailsBuilder;
  final bool allowCreate, allowEdit, allowDelete;
  final VoidCallback onRefresh;
  final VoidCallback onCreate;
  final ValueChanged<T> onEdit;
  final ValueChanged<T> onDelete;
  final ValueChanged<T> onSelect;
  final Future<String?> Function(T item)? canDelete;

  /// Feature-owned delete flow, used when dependent records need a guided sheet.
  final ValueChanged<T>? onDeleteRequested;
  final ValueChanged<List<T>>? onDeleteSelected;
  final IconData icon;
  final Widget Function(BuildContext context, T item, VoidCallback open)?
  mobileCardBuilder;
  final Widget Function(BuildContext context, T item)? detailsActionsBuilder;
  /// Optional fixed footer for feature-owned desktop detail actions.
  final Widget Function(BuildContext context, T item)? desktopDetailsActionsBuilder;
  final bool showDetailsSubtitle;
  final Comparator<T>? defaultComparator;
  /// Optional raw sort value for a reference column displaying a quantity.
  final Comparable<Object>? Function(T item)? referenceSortValue;
  final List<Widget> toolbarActions;
  final Widget? listControls;
  final bool mobileAddInHeader;
  final bool desktopCompactHeader;
  final Widget? searchTrailing;
  final List<AppDataColumn<T>> extraColumns;
  final bool compactTableToolbar;
  final List<FilterOption> customerOptions;
  final String? customerLabel;
  final bool Function(T, Set<String>)? customerMatches;
  final FilterSection? extraFilter;
  final bool Function(T, Set<String>)? extraFilterMatches;
  final Widget Function(BuildContext, T)? mobileStatusBuilder;
  final String? filteredReportLabel;
  final ValueChanged<List<T>>? onFilteredReport;

  @override
  State<AppCrudWorkspace<T>> createState() => _AppCrudWorkspaceState<T>();
}

class _AppCrudWorkspaceState<T> extends State<AppCrudWorkspace<T>> {
  late final MobileShellController _mobileShell;
  late final ShellController _desktopShell;
  final ScrollController _headerScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _mobileShell = MobileShellController(
      drawerController: widget.drawerController,
    );
    _desktopShell = ShellController(
      rightWidth: 360,
      leftVisible: false,
      rightVisible: false,
    );
  }

  @override
  void dispose() {
    _headerScrollController.dispose();
    _mobileShell.dispose();
    _desktopShell.dispose();
    super.dispose();
  }

  void _select(T item, {required bool compact}) {
    widget.onSelect(item);
    if (compact) {
      showAppCrudDetailsSheet(
        context,
        title: widget.titleOf(item),
        subtitle: widget.showDetailsSubtitle ? widget.subtitleOf(item) : null,
        body: widget.detailsBuilder(context, item),
        actions:
            widget.detailsActionsBuilder?.call(context, item) ??
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                label: widget.labels.edit,
                icon: Icons.edit_outlined,
                variant: AppButtonVariant.tonal,
                onPressed: () {
                  Navigator.of(context).pop();
                  if (widget.allowEdit) widget.onEdit(item);
                },
              ),
            ),
      );
    } else if (ResponsiveHelper.of(context).isExpanded) {
      _desktopShell.right.show();
    } else {
      _mobileShell.openRight();
    }
  }

  Future<void> _delete(T item) async {
    if (!widget.allowDelete) return;
    if (widget.onDeleteRequested != null) {
      widget.onDeleteRequested!(item);
      return;
    }
    final blocked = await widget.canDelete?.call(item);
    if (!mounted) return;
    if (blocked != null) {
      AppToast.warning(blocked);
      return;
    }
    final confirmed = await AppDialogs.destructive(
      context,
      title: widget.labels.deleteTitle,
      message: widget.labels.deleteMessage(widget.titleOf(item)),
      cancelLabel: widget.labels.cancel,
      destructiveLabel: widget.labels.delete,
    );
    if (confirmed) widget.onDelete(item);
  }

  Future<void> _deleteSelected(List<T> items) async {
    if (!widget.allowDelete) return;
    if (items.isEmpty) return;
    if (widget.onDeleteSelected != null) {
      widget.onDeleteSelected!(items);
      return;
    }
    final deletable = <T>[];
    var blockedCount = 0;
    String? firstReason;
    for (final item in items) {
      final reason = await widget.canDelete?.call(item);
      if (!mounted) return;
      if (reason == null) {
        deletable.add(item);
      } else {
        blockedCount++;
        firstReason ??= reason;
      }
    }
    if (blockedCount > 0) {
      AppToast.warning(
        '$blockedCount ${widget.labels.table.selected}: $firstReason',
      );
    }
    if (deletable.isEmpty) return;
    final confirmed = await AppDialogs.destructive(
      context,
      title: widget.labels.deleteTitle,
      message: widget.labels.deleteMessage(
        '${deletable.length} ${widget.labels.table.selected}',
      ),
      cancelLabel: widget.labels.cancel,
      destructiveLabel: widget.labels.delete,
    );
    if (confirmed) {
      for (final item in deletable) {
        widget.onDelete(item);
      }
    }
  }

  // All matching rows, before pagination. Use the exact same query as the list.
  AppTableQuery _effectiveQuery() {
    final validExtra = widget.extraFilter?.options.map((o) => 'extra:${o.id}').toSet() ?? const <String>{};
    final validIds = widget.query.filterIds.where((id) => !id.startsWith('extra:') || validExtra.contains(id)).toSet();
    return validIds.length == widget.query.filterIds.length
        ? widget.query : widget.query.withFilters(validIds);
  }

  Widget _reportAction({required bool compact}) {
    final label = widget.filteredReportLabel!;
    final enabled = !widget.isLoading && widget.itemsLoaded &&
        _applyQuery(widget.items, _effectiveQuery()).isNotEmpty;
    void report() {
      final rows = _applyQuery(widget.items, _effectiveQuery());
      if (rows.isNotEmpty) widget.onFilteredReport?.call(List<T>.unmodifiable(rows));
    }
    return compact
        ? IconButton(tooltip: label, icon: const Icon(Icons.summarize_outlined),
            onPressed: enabled ? report : null)
        : AppButton(label: label, icon: Icons.summarize_outlined,
            variant: AppButtonVariant.outline, onPressed: enabled ? report : null);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper.of(context);
    final content = _content(responsive.isCompact);
    final details = _detailsPanel();

    if (responsive.isExpanded) {
      return DesktopShellScaffold(
        controller: _desktopShell,
        center: content,
        right: details,
      );
    }

    if (responsive.isMedium) {
      return TabletShellScaffold(
        controller: _mobileShell,
        navItems: [TabletNavItem(icon: widget.icon, label: widget.title)],
        header: Text(
          widget.title,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        body: content,
        detailPanel: details,
        initiallyCollapsed: true,
        detailPanelWidth: 340,
      );
    }

    return ListenableBuilder(
      listenable: _mobileShell,
      builder: (context, _) => PopScope<Object?>(
        canPop: !(widget.drawerController?.isOpen ?? false),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && (widget.drawerController?.isOpen ?? false)) {
            widget.drawerController?.close();
          }
        },
        child: MobileShellScaffold(
          controller: _mobileShell,
          topBar: MorphingHeader(
            title: widget.title,
            scrollCtrl: _headerScrollController,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: widget.drawerController?.open,
              icon: const NotificationMenuIcon(),
            ),
            actions: [
              if (widget.onFilteredReport != null && widget.filteredReportLabel != null)
                _reportAction(compact: true),
              if (widget.mobileAddInHeader)
                IconButton(
                  tooltip: widget.dependencyMessage ?? widget.labels.add,
                  onPressed:
                      !widget.allowCreate ||
                          widget.saving ||
                          widget.dependencyMessage != null
                      ? null
                      : widget.onCreate,
                  icon: widget.saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_rounded),
                ),
              IconButton(
                tooltip: widget.labels.table.refresh,
                onPressed: widget.isRefreshing ? null : widget.onRefresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: content,
          showEdgeStrips: false,
        ),
      ),
    );
  }

  Widget _content(bool compact) {
    final medium = ResponsiveHelper.of(context).isMedium;
    final desktop = ResponsiveHelper.of(context).isExpanded;
    final hasFilters = widget.statusOptions.isNotEmpty || widget.customerLabel != null || widget.extraFilter != null;
    final query = _effectiveQuery();
    final queried = _applyQuery(widget.items, query);
    final normalized = query.clampToTotal(queried.length);
    if (normalized != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onQueryChanged(normalized);
      });
    }
    final start = (normalized.page - 1) * normalized.pageSize;
    final pageRows = start >= queried.length
        ? <T>[]
        : queried.sublist(
            start,
            (start + normalized.pageSize).clamp(0, queried.length),
          );

    return AppResponsiveContent(
      maxWidth: double.infinity,
      compactPadding: AppSpacing.xs,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            AppSectionHeader(
              workspace: ResponsiveHelper.of(context).isExpanded,
              icon:
                  widget.desktopCompactHeader &&
                      ResponsiveHelper.of(context).isExpanded
                  ? widget.icon
                  : null,
              title: widget.title,
              description:
                  widget.desktopCompactHeader &&
                      ResponsiveHelper.of(context).isExpanded
                  ? null
                  : widget.description,
              count: widget.items.length,
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (medium && widget.drawerController != null) ...[
                    NotificationMenuBadge(
                      child: AppIconButton(
                        icon: Icons.menu_rounded,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).openAppDrawerTooltip,
                        onPressed: widget.drawerController!.open,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  if (widget.onFilteredReport != null && widget.filteredReportLabel != null) ...[
                    _reportAction(compact: medium),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  AppButton(
                    label: widget.labels.add,
                    icon: Icons.add,
                    loading: widget.saving,
                    onPressed:
                        widget.allowCreate &&
                            !widget.saving &&
                            widget.dependencyMessage == null
                        ? widget.onCreate
                        : null,
                    tooltip: widget.dependencyMessage,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (widget.dependencyMessage != null) ...[
            AppAlertCard(
              title: widget.labels.requiredDataTitle,
              message: widget.dependencyMessage!,
              icon: Icons.account_tree_outlined,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Expanded(
            child: AppDataTable<T>(
              rows: pageRows,
              rowKey: widget.rowKey,
              columns: _columns(),
              inlineFilters: desktop && widget.compactTableToolbar,
              compactFeedback: widget.compactTableToolbar,
              query: normalized,
              totalCount: queried.length,
              onQueryChanged: widget.onQueryChanged,
              labels: widget.labels.table,
              isInitialLoading:
                  widget.isLoading &&
                  !widget.itemsLoaded &&
                  widget.items.isEmpty,
              isRefreshing: widget.isRefreshing,
              isOffline: widget.isOffline,
              isStale: widget.refreshError != null,
              error: widget.items.isEmpty
                  ? widget.error ?? widget.refreshError
                  : null,
              onRefresh: () async => widget.onRefresh(),
              onRetry: widget.onRefresh,
              onClearQuery: () => widget.onQueryChanged(const AppTableQuery()),
              onRowTap: (item) => _select(item, compact: compact),
              selectionMode: AppTableSelectionMode.multiple,
              selectionRows: widget.items,
              bulkActions: [
                AppTableBulkAction<T>(
                  id: 'delete',
                  label: widget.labels.delete,
                  icon: Icons.delete_outline,
                  destructive: true,
                  onPressed: _deleteSelected,
                ),
              ],
              mobileItemBuilder: (_, item) => _mobileCard(item),
              filterConfig: hasFilters ? _filterConfig() : null,
              filterState: hasFilters
                  ? FilterState(checkboxSelections: {
                      'status': normalized.filterIds.where((id) => !id.startsWith('extra:') && (widget.customerLabel == null || !id.startsWith('customer:'))).toSet(),
                      if (widget.customerLabel != null)
                        'customer': normalized.filterIds.where((id) => id.startsWith('customer:')).map((id) => id.substring(9)).toSet(),
                       if (widget.extraFilter case final section?)
                         section.id: normalized.filterIds.where((id) => id.startsWith('extra:')).map((id) => id.substring(6)).toSet(),
                    })
                  : null,
              onFilterChanged: hasFilters
                  ? (filters) => widget.onQueryChanged(normalized.withFilters({
                      ...?filters.checkboxSelections['status'],
                      for (final id in filters.checkboxSelections['customer'] ?? const <String>{}) 'customer:$id',
                       if (widget.extraFilter case final section?)
                         for (final id in filters.checkboxSelections[section.id] ?? const <String>{}) 'extra:$id',
                    }))
                  : null,
              enableColumnReordering: true,
              enableColumnResizing: true,
              summaries:
                  compact ||
                      (widget.desktopCompactHeader &&
                          ResponsiveHelper.of(context).isExpanded)
                  ? const []
                  : [
                      AppTableSummary(
                        label: widget.labels.total,
                        value: queried.length.toString(),
                        icon: widget.icon,
                      ),
                    ],
              toolbarActions: widget.toolbarActions,
              searchTrailing: widget.searchTrailing,
              toolbarFooter: widget.listControls,
            ),
          ),
        ],
      ),
    );
  }

  List<T> _applyQuery(List<T> source, AppTableQuery query) {
    final search = query.search.trim().toLowerCase();
    final statuses = query.filterIds.where((id) => !id.startsWith('extra:') && (widget.customerLabel == null || !id.startsWith('customer:'))).toSet();
    final extra = query.filterIds.where((id) => id.startsWith('extra:')).map((id) => id.substring(6)).toSet();
    final customers = widget.customerLabel == null ? const <String>{} : query.filterIds.where((id) => id.startsWith('customer:')).map((id) => id.substring(9)).toSet();
    final rows = source
        .where((item) {
          final statusMatches =
              statuses.isEmpty || statuses.contains(widget.statusOf(item));
          return statusMatches &&
              (customers.isEmpty || widget.customerMatches?.call(item, customers) == true) &&
              (extra.isEmpty || widget.extraFilterMatches?.call(item, extra) == true) &&
               widget.matches(item, search);
        })
        .toList(growable: true);
    if (query.sorts.isEmpty && widget.defaultComparator != null) {
      rows.sort(widget.defaultComparator);
    } else if (query.sorts.isNotEmpty) {
      final sort = query.sorts.first;
      rows.sort((a, b) {
        final left = _sortValue(sort.columnId, a);
        final right = _sortValue(sort.columnId, b);
        final result = compareAppTableValues(left, right);
        return sort.direction == AppTableSortDirection.ascending
            ? result
            : -result;
      });
    }
    return rows;
  }

  Object? _sortValue(String column, T item) {
    switch (column) {
      case 'primary': return widget.titleOf(item);
      case 'description': return widget.subtitleOf(item);
      case 'reference':
        return widget.referenceSortValue != null
            ? widget.referenceSortValue!(item) : widget.metaOf(item);
      case 'status': return widget.statusOf(item);
      default:
        final extra = widget.extraColumns.where((c) => c.id == column && c.sortable).firstOrNull;
        if (extra == null) return widget.titleOf(item);
        return extra.sortValue != null ? extra.sortValue!(item) : extra.value(item);
    }
  }

  List<AppDataColumn<T>> _columns() => [
    AppDataColumn<T>(
      id: 'primary',
      label: widget.labels.primary,
      value: widget.titleOf,
      width: double.nan,
      minWidth: 150,
      required: true,
      sortable: true,
    ),
    AppDataColumn<T>(
      id: 'description',
      label: widget.labels.description,
      value: widget.subtitleOf,
      width: double.nan,
      minWidth: 180,
      sortable: true,
    ),
    AppDataColumn<T>(
      id: 'reference',
      label: widget.labels.reference,
      value: widget.referenceSortValue == null ? widget.metaOf : widget.referenceSortValue!,
      displayValue: widget.referenceSortValue == null ? null : (_, item) => widget.metaOf(item),
      sortValue: widget.referenceSortValue,
      width: 150,
      minWidth: 100,
      sortable: true,
    ),
    AppDataColumn<T>(
      id: 'status',
      label: widget.labels.status,
      value: (item) => widget.statusOf(item),
      width: 130,
      minWidth: 100,
      sortable: true,
      cellBuilder: (_, item) => AppStatusBadge(
        label: widget.statusLabelOf(widget.statusOf(item)),
        tone: _tone(widget.statusOf(item)),
      ),
    ),
    ...widget.extraColumns,
    AppDataColumn<T>(
      id: 'actions',
      label: widget.labels.actions,
      value: (_) => '',
      width: 64,
      minWidth: 56,
      maxWidth: 72,
      required: true,
      resizable: false,
      reorderable: false,
      alignment: AlignmentDirectional.center,
      cellBuilder: (_, item) => AppTableRowActions<T>(
        row: item,
        tooltip: widget.labels.actions,
        actions: [
          AppTableRowAction<T>(
            id: 'view',
            label: widget.labels.view,
            icon: Icons.visibility_outlined,
            onPressed: (value) => _select(value, compact: false),
          ),
          if (widget.allowEdit)
            AppTableRowAction<T>(
              id: 'edit',
              label: widget.labels.edit,
              icon: Icons.edit_outlined,
              onPressed: widget.onEdit,
            ),
          if (widget.allowDelete)
            AppTableRowAction<T>(
              id: 'delete',
              label: widget.labels.delete,
              icon: Icons.delete_outline,
              destructive: true,
              onPressed: _delete,
            ),
        ],
      ),
    ),
  ];

  Widget _mobileCard(T item) =>
      widget.mobileCardBuilder?.call(
        context,
        item,
        () => _select(item, compact: true),
      ) ??
      AppCard(
        onTap: () => _select(item, compact: true),
        child: Row(
          children: [
            Icon(widget.icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.titleOf(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    widget.subtitleOf(item),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (widget.metaOf(item).isNotEmpty)
                    Text(
                      widget.metaOf(item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                ],
              ),
            ),
            widget.mobileStatusBuilder?.call(context, item) ?? AppStatusBadge(
              label: widget.statusLabelOf(widget.statusOf(item)),
              tone: _tone(widget.statusOf(item)),
            ),
            AppTableRowActions<T>(
              row: item,
              tooltip: widget.labels.actions,
              actions: [
                AppTableRowAction<T>(
                  id: 'view',
                  label: widget.labels.view,
                  icon: Icons.visibility_outlined,
                  onPressed: (value) => _select(value, compact: true),
                ),
                if (widget.allowEdit)
                  AppTableRowAction<T>(
                    id: 'edit',
                    label: widget.labels.edit,
                    icon: Icons.edit_outlined,
                    onPressed: widget.onEdit,
                  ),
                if (widget.allowDelete)
                  AppTableRowAction<T>(
                    id: 'delete',
                    label: widget.labels.delete,
                    icon: Icons.delete_outline,
                    destructive: true,
                    onPressed: _delete,
                  ),
              ],
            ),
          ],
        ),
      );

  FilterConfig _filterConfig() => FilterConfig(
    title: widget.labels.status,
    applyLabel: widget.labels.filterApply,
    resetLabel: widget.labels.filterReset,
    sections: [
      if (widget.statusOptions.isNotEmpty) FilterSection(
        id: 'status',
        title: widget.labels.status,
        type: FilterOptionType.checkbox,
        options: [
          for (final status in widget.statusOptions)
            FilterOption(id: status, label: widget.statusLabelOf(status)),
        ],
      ),
      if (widget.customerLabel != null) FilterSection(
        id: 'customer',
        title: widget.customerLabel!,
        type: FilterOptionType.checkbox,
        options: widget.customerOptions,
      ),
      if (widget.extraFilter case final section?) section,
    ],
  );

  Widget _detailsPanel() {
    final selected = widget.selectedItem;
    if (selected == null) {
      return AppEmptyState(
        icon: Icons.touch_app_outlined,
        title: widget.labels.selectRecord,
        message: widget.labels.selectRecordMessage,
      );
    }
    return _DetailsPanel(
      title: widget.titleOf(selected),
      editLabel: widget.labels.edit,
      closeLabel: widget.labels.close,
      onEdit: widget.desktopDetailsActionsBuilder == null && widget.allowEdit
          ? () => widget.onEdit(selected)
          : null,
      actions: widget.desktopDetailsActionsBuilder?.call(context, selected),
      onClose: () {
        _desktopShell.right.hide();
        _mobileShell.closeRight();
      },
      child: widget.detailsBuilder(context, selected),
    );
  }

  AppStatusTone _tone(String status) => switch (status) {
    'active' || 'completed' || 'delivered' || 'synced' => AppStatusTone.success,
    'cancelled' || 'failed' || 'inactive' => AppStatusTone.danger,
    'loading' ||
    'in_transit' ||
    'pending' ||
    'pending_create' ||
    'pending_update' ||
    'pending_delete' => AppStatusTone.warning,
    'confirmed' || 'planned' => AppStatusTone.info,
    _ => AppStatusTone.neutral,
  };
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({
    required this.title,
    required this.editLabel,
    required this.closeLabel,
    required this.child,
    required this.onEdit,
    required this.onClose,
    this.actions,
  });

  final String title;
  final String editLabel;
  final String closeLabel;
  final Widget child;
  final VoidCallback? onEdit;
  final VoidCallback onClose;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (onEdit != null || actions == null)
              AppIconButton(
                icon: Icons.edit_outlined,
                tooltip: editLabel,
                onPressed: onEdit,
              ),
            AppIconButton(
              icon: Icons.close,
              tooltip: closeLabel,
              onPressed: onClose,
            ),
          ],
        ),
      ),
      const AppDivider(),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: child,
        ),
      ),
      if (actions != null) ...[
        const AppDivider(),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: actions!,
        ),
      ],
    ],
  );
}

class AppRecordDetails extends StatelessWidget {
  const AppRecordDetails({super.key, required this.values});

  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final value in values)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: AppLabelValue(label: value.$1, value: value.$2),
        ),
    ],
  );
}

Future<void> showAdaptiveAppForm(
  BuildContext context, {
  required String title,
  required Widget child,
  Widget? actions,
  bool scrollBody = true,
}) async {
  if (ResponsiveHelper.of(context).isExpanded) {
    await showDialog<void>(
      context: context,
      builder: (_) => AppDialog(
        title: title,
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820, maxHeight: 720),
          child: actions != null && scrollBody
              ? SingleChildScrollView(child: child)
              : child,
        ),
        actions: actions == null ? const [] : [actions],
      ),
    );
  } else {
    await AppBottomSheet.show<void>(
      context,
      title: title,
      body: child,
      actions: actions,
      scrollBody: scrollBody,
      expand: true,
    );
  }
}
