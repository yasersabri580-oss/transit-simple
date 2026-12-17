import 'package:flutter/material.dart';
import 'package:transit/core/widgets/compound/app_feedback_states.dart';
import 'package:transit/core/widgets/primitives/app_loading.dart';

/// A reusable data table widget for master-data modules.
///
/// Wraps Flutter's [DataTable] with:
/// - Loading indicator state
/// - Friendly empty state
/// - Horizontal scroll for small screens
/// - Consistent styling via the app theme
@Deprecated('Use the typed AppDataTable<T> for new and migrated screens.')
class MasterDataTable extends StatelessWidget {
  const MasterDataTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.emptyMessage,
    this.isLoading = false,
  });

  final List<DataColumn> columns;
  final List<DataRow> rows;
  final String emptyMessage;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const AppLoading();
    }

    if (rows.isEmpty) {
      return AppEmptyState(icon: Icons.inbox_outlined, title: emptyMessage);
    }

    return ListView(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            border: TableBorder.all(
              color: Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            columns: columns,
            rows: rows,
          ),
        ),
      ],
    );
  }
}
