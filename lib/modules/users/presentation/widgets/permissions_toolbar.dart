import 'permissions_matrix.dart'
    show canEditRolePermissions, rolePermissionAction;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/widgets/app_ui.dart';

import 'permission_models.dart';
import 'permission_strings.dart';
import 'role_permissions_controller.dart'; // RolePermissionsEditorCubit + State

/// Above this width the toolbar is one row; below it, two.
const double _kToolbarWideBreakpoint = 900;

// ════════════════════════════════════════════════════════════════════════
// Toolbar: search · filter chips · select all · clear all
// ════════════════════════════════════════════════════════════════════════

class PermissionsToolbar extends StatefulWidget {
  final RolesL10n l10n;

  /// ALL permissions of the role (unfiltered). Select all / Clear all act on
  /// the ones that currently match the search + filter.
  final List<PermissionItem> items;

  const PermissionsToolbar({
    super.key,
    required this.l10n,
    required this.items,
  });

  @override
  State<PermissionsToolbar> createState() => _PermissionsToolbarState();
}

class _PermissionsToolbarState extends State<PermissionsToolbar> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _filterLabel(PermissionFilter f) => switch (f) {
    PermissionFilter.all => widget.l10n.filterAll,
    PermissionFilter.granted => widget.l10n.grantedLabel,
    PermissionFilter.notGranted => widget.l10n.notGrantedLabel,
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RolePermissionsEditorCubit>();
    final l10n = widget.l10n;

    return BlocBuilder<RolePermissionsEditorCubit, RolePermissionsEditorState>(
      builder: (context, state) {
        final visible = cubit.visibleItems(widget.items, l10n);
        final visibleGranted = cubit.grantedCount(visible);

        final canSelect =
            canEditRolePermissions(context, state.roleUuid) &&
            !state.isSaving &&
            visible.isNotEmpty &&
            visibleGranted < visible.length;
        final canClear =
            canEditRolePermissions(context, state.roleUuid) &&
            !state.isSaving &&
            visibleGranted > 0;

        // With a search/filter active, show how many rows the button changes.
        final selectLabel = state.hasActiveFilter
            ? '${l10n.selectAll} (${visible.length - visibleGranted})'
            : l10n.selectAll;
        final clearLabel = state.hasActiveFilter
            ? '${l10n.clearAll} ($visibleGranted)'
            : l10n.clearAll;

        final search = TextField(
          controller: _text,
          onChanged: (value) {
            cubit.setQuery(value);
            // Refresh the clear (X) icon even when the normalized query
            // didn't change (e.g. the user typed only spaces).
            setState(() {});
          },
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: _text.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.clearSearch,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _text.clear();
                      cubit.setQuery('');
                      setState(() {});
                    },
                  ),
          ),
        );

        final chips = <Widget>[
          for (final f in PermissionFilter.values)
            ChoiceChip(
              label: Text(_filterLabel(f)),
              selected: state.filter == f,
              onSelected: (_) => cubit.setFilter(f),
              visualDensity: VisualDensity.compact,
            ),
        ];

        final selectBtn = OutlinedButton.icon(
          onPressed: canSelect
              ? rolePermissionAction(
                  context,
                  state.roleUuid,
                  () => cubit.setMany([for (final p in visible) p.id], true),
                )
              : null,
          icon: const Icon(Icons.select_all_rounded, size: 18),
          label: Text(selectLabel),
        );

        final clearBtn = OutlinedButton.icon(
          onPressed: canClear
              ? rolePermissionAction(
                  context,
                  state.roleUuid,
                  () => cubit.setMany([for (final p in visible) p.id], false),
                )
              : null,
          icon: const Icon(Icons.deselect_rounded, size: 18),
          label: Text(clearLabel),
        );

        return LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < 600) {
              return Row(
                children: [
                  Expanded(
                    child: AppSearchField(
                      hint: l10n.searchHint,
                      controller: _text,
                      compact: true,
                      debounce: Duration.zero,
                      onChanged: cubit.setQuery,
                      onFilterPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (sheetContext) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final filter in PermissionFilter.values)
                                ListTile(
                                  title: Text(_filterLabel(filter)),
                                  selected: state.filter == filter,
                                  leading: Icon(
                                    state.filter == filter
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                  ),
                                  onTap: () {
                                    cubit.setFilter(filter);
                                    Navigator.pop(sheetContext);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l10n.permissions,
                    enabled:
                        canEditRolePermissions(context, state.roleUuid) &&
                        !state.isSaving,
                    onSelected: (action) => cubit.setMany([
                      for (final item in visible) item.id,
                    ], action == 'select'),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'select',
                        enabled: canSelect,
                        child: Text(selectLabel),
                      ),
                      PopupMenuItem(
                        value: 'clear',
                        enabled: canClear,
                        child: Text(clearLabel),
                      ),
                    ],
                  ),
                ],
              );
            }
            if (box.maxWidth >= _kToolbarWideBreakpoint) {
              return Row(
                children: [
                  SizedBox(width: 320, child: search),
                  const SizedBox(width: 12),
                  for (final chip in chips) ...[chip, const SizedBox(width: 8)],
                  const Spacer(),
                  selectBtn,
                  const SizedBox(width: 8),
                  clearBtn,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                search,
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [...chips, selectBtn, clearBtn],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Save bar (goes under the table)
// ════════════════════════════════════════════════════════════════════════

class PermissionsSaveBar extends StatelessWidget {
  final RolesL10n l10n;
  final VoidCallback onSave;

  const PermissionsSaveBar({
    super.key,
    required this.l10n,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cubit = context.read<RolePermissionsEditorCubit>();

    return BlocBuilder<RolePermissionsEditorCubit, RolePermissionsEditorState>(
      builder: (context, state) {
        final dirty = state.isDirty;

        return LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < 600) {
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: dirty && !state.isSaving
                          ? cubit.discard
                          : null,
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: dirty && !state.isSaving
                          ? rolePermissionAction(
                              context,
                              state.roleUuid,
                              onSave,
                            )
                          : null,
                      child: Text(state.isSaving ? l10n.saving : l10n.save),
                    ),
                  ),
                ],
              );
            }

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: dirty
                    ? cs.primaryContainer.withOpacity(0.35)
                    : cs.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: dirty
                      ? cs.primary.withOpacity(0.4)
                      : cs.outlineVariant.withOpacity(0.5),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    dirty
                        ? Icons.edit_note_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 20,
                    color: dirty ? cs.primary : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dirty ? l10n.unsavedChanges : l10n.noUnsavedChanges,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (dirty)
                          Text(
                            l10n.pendingChanges(
                              state.addedCount,
                              state.removedCount,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (dirty)
                    TextButton(
                      onPressed: state.isSaving ? null : cubit.discard,
                      child: Text(l10n.discard),
                    ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: dirty && !state.isSaving
                        ? rolePermissionAction(context, state.roleUuid, onSave)
                        : null,
                    icon: state.isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined, size: 18),
                    label: Text(state.isSaving ? l10n.saving : l10n.save),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
