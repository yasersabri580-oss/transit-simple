import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../app_tokens.dart';
import 'app_table_models.dart';

class AppDataGridSource<T> extends DataGridSource {
  AppDataGridSource({
    required List<T> rows,
    required List<AppDataColumn<T>> columns,
  }) : _columns = columns {
    _rebuild(rows);
  }

  List<AppDataColumn<T>> _columns;
  List<DataGridRow> _gridRows = const [];

  void update({
    required List<T> rows,
    required List<AppDataColumn<T>> columns,
  }) {
    _columns = columns;
    _rebuild(rows);
    notifyDataSourceListeners();
  }

  T? rowFor(DataGridRow row) => row is _AppDataGridRow<T> ? row.item : null;

  void _rebuild(List<T> rows) {
    final visible = _columns.where((column) => column.visible).toList();
    _gridRows = [
      for (final item in rows)
        _AppDataGridRow<T>(
          item,
          cells: [
            for (final column in visible)
              DataGridCell<Object?>(
                columnName: column.id,
                value: column.value(item),
              ),
          ],
        ),
    ];
  }

  @override
  List<DataGridRow> get rows => _gridRows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final item = rowFor(row);
    final visible = _columns.where((column) => column.visible).toList();
    final values = {
      for (final cell in row.getCells()) cell.columnName: cell.value,
    };
    return DataGridRowAdapter(
      cells: [
        for (final column in visible)
          Builder(
            builder: (context) {
              final value = values[column.id];
              final text = item != null && column.displayValue != null
                  ? column.displayValue!(context, item)
                  : value?.toString() ?? '';
              final theme = Theme.of(context);
              return Semantics(
                label: column.semanticLabel,
                child: Container(
                  alignment: column.alignment,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: DefaultTextStyle.merge(
                    style:
                        theme.dataTableTheme.dataTextStyle ??
                        theme.textTheme.bodyMedium!,
                    child: item != null && column.cellBuilder != null
                        ? column.cellBuilder!(context, item)
                        : Tooltip(
                            message: text,
                            triggerMode: TooltipTriggerMode.manual,
                            child: Text(
                              text,
                              textDirection: column.textDirection,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

// The grid can keep a virtualized row across resize or a data refresh.
// Keep its item with the row so its custom cells and actions stay available.
class _AppDataGridRow<T> extends DataGridRow {
  const _AppDataGridRow(this.item, {required super.cells});

  final T item;
}
