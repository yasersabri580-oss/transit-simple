import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/permissions/permission_catalog.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_state.dart';

import 'permission_models.dart';
import 'permission_strings.dart';
import 'role_permissions_controller.dart'; // RolePermissionsEditorCubit + State

/// Inner width at which the table switches from stacked tiles (phones, small
/// tablets) to a 4-column grid. It is measured on the widget itself, not on
/// the screen, so it also behaves inside a narrow side panel.
const double _kWideBreakpoint = 760;
const double _kAccessColumnWidth = 88;

/// Lets the roles list (left panel) know whether the permissions editor
/// (center panel) has unsaved edits, without the two widgets knowing about
/// each other. The editor writes it; the list reads it before switching roles.
class PermissionEditGuard {
  PermissionEditGuard._();

  static final ValueNotifier<bool> hasUnsavedChanges = ValueNotifier<bool>(
    false,
  );
}

/// Permission ids (as `PermissionItem.id` strings) that the SAVED state gives
/// to [roleId]. [roleId] is `RoleEntity.syncUuid`, which is what
/// `RolePermissionEntity.roleSyncUuid` points at.
bool canEditRolePermissions(BuildContext context, String? roleUuid) =>
    canAccess(context, 'permission.manage') &&
    roleUuid != null &&
    context.read<AccessibilityBloc>().state.roles.any(
      (r) => r.syncUuid == roleUuid && r.name != 'admin' && r.deletedAt == null,
    );
VoidCallback? rolePermissionAction(
  BuildContext context,
  String? roleUuid,
  VoidCallback action,
) {
  if (!canEditRolePermissions(context, roleUuid)) return null;
  return () {
    if (canEditRolePermissions(context, roleUuid)) action();
  };
}

Set<String> serverGrantedIds(AccessibilityState state, String? roleId) {
  final granted = <String>{};

  if (roleId == null) return granted;
  for (final rp in state.rolePermissions) {
    if (rp.deletedAt != null) continue;
    if (rp.roleSyncUuid == roleId) granted.add(rp.permissionId.toString());
  }
  return granted;
}

/// All permissions, each flagged with whether [roleId] holds it in the saved
/// state (`item.roleGrants[roleId]`). Unsaved edits live in
/// [RolePermissionsEditorCubit], not here.
List<PermissionItem> buildRolePermissionItems(
  AccessibilityState state,
  String? roleId,
) {
  final granted = serverGrantedIds(state, roleId);
  final branchEnabled =
      sl.isRegistered<TenantManager>() &&
      sl<TenantManager>().hasAdditionalBranches;
  final role = state.roles.where((r) => r.syncUuid == roleId).firstOrNull;

  if (roleId == null) return [];
  return [
    for (final perm in state.permissions)
      if (perm.deletedAt == null &&
          isTransityPermission(perm.name) &&
          (!branchPermissionNames.contains(perm.name) ||
              (branchEnabled &&
                  (!ownerOnlyPermission(perm.name) || role?.name == 'admin'))))
        PermissionItem(
          id: perm.syncUuid.toString(),
          name: perm.name,
          module: perm.module,
          action: perm.action,
          category: _categoryOf(perm.module),
          roleGrants: {roleId: granted.contains(perm.syncUuid.toString())},
        ),
  ];
}

/// Safe replacement for `values.firstWhere(...)`, which throws a StateError
/// on any module the enum doesn't know. Same fallback as
/// `PermissionItem.fromJson`.
PermissionCategory _categoryOf(String module) {
  for (final c in PermissionCategory.values) {
    if (c.name == module) return c;
  }
  return PermissionCategory.setting;
}

/// Permissions of ONE role: a tab per module, and the module's actions
/// (view / create / edit / delete ...) as rows with a checkbox.
///
/// Ticks are written to the [RolePermissionsEditorCubit] (a draft); nothing
/// reaches the AccessibilityBloc until the panel's Save button is pressed.
/// Search and filter come from the same cubit. Each module page has its own
/// Select all / Clear all.
///
/// Must sit under a `BlocProvider<RolePermissionsEditorCubit>`.
/// Needs a bounded height (put it in an Expanded / SizedBox).
class PermissionsMatrixTable extends StatelessWidget {
  /// `RoleEntity.syncUuid` of the role to show.
  final String? roleId;

  const PermissionsMatrixTable({super.key, this.roleId});

  @override
  Widget build(BuildContext context) {
    // select (not read): rebuild when the language changes.
    final lang = context.select(
      (LanguageCubit c) => c.state.locale.languageCode,
    );
    final l10n = RolesL10n(lang);

    return BlocBuilder<AccessibilityBloc, AccessibilityState>(
      builder: (context, accessState) {
        final items = buildRolePermissionItems(accessState, roleId);
        context.read<RolePermissionsEditorCubit>().configureCatalog(items);
        if (items.isEmpty) {
          return _CardShell(
            child: _Placeholder(
              text: l10n.noRoleData,
              loading: accessState.isLoading,
            ),
          );
        }

        return BlocBuilder<
          RolePermissionsEditorCubit,
          RolePermissionsEditorState
        >(
          builder: (context, _) {
            final cubit = context.read<RolePermissionsEditorCubit>();
            final visible = cubit.visibleItems(items, l10n);
            if (visible.isEmpty) {
              return _CardShell(
                child: _Placeholder(
                  text: l10n.noResults,
                  icon: Icons.search_off_rounded,
                ),
              );
            }

            final byModule = <PermissionCategory, List<PermissionItem>>{};
            for (final p in visible) {
              byModule.putIfAbsent(p.category, () => []).add(p);
            }
            // Show an honest, non-editable tab on older servers. Do not
            // add synthetic permission IDs to the draft or save payload.
            if (!cubit.state.hasActiveFilter &&
                !items.any((p) => p.category == PermissionCategory.notification)) {
              byModule[PermissionCategory.notification] = const [];
            }
            final modules = [
              for (final c in PermissionCategory.values)
                if (byModule.containsKey(c)) c,
            ];

            return _ModuleTabs(
              l10n: l10n,
              modules: modules,
              byModule: byModule,
            );
          },
        );
      },
    );
  }
}

// ── Card shell ───────────────────────────────────────────────────────────

class _CardShell extends StatelessWidget {
  final Widget child;

  const _CardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: child,
    );
  }
}

// ── Tabs ─────────────────────────────────────────────────────────────────

/// Owns its own [TabController] so that searching / filtering (which can hide
/// modules) keeps you on the module you were looking at instead of jumping
/// back to the first tab.
class _ModuleTabs extends StatefulWidget {
  final RolesL10n l10n;
  final List<PermissionCategory> modules;
  final Map<PermissionCategory, List<PermissionItem>> byModule;

  const _ModuleTabs({
    required this.l10n,
    required this.modules,
    required this.byModule,
  });

  @override
  State<_ModuleTabs> createState() => _ModuleTabsState();
}

class _ModuleTabsState extends State<_ModuleTabs>
    with TickerProviderStateMixin {
  late TabController _tab;
  PermissionCategory? _selected;

  @override
  void initState() {
    super.initState();
    _tab = _createController();
  }

  TabController _createController() {
    final modules = widget.modules;
    final at = _selected == null ? -1 : modules.indexOf(_selected!);
    final index = at < 0 ? 0 : at;
    _selected = modules[index];

    final c = TabController(
      length: modules.length,
      vsync: this,
      initialIndex: index,
    );
    c.addListener(() {
      if (!c.indexIsChanging && c.index < widget.modules.length) {
        _selected = widget.modules[c.index];
      }
    });
    return c;
  }

  @override
  void didUpdateWidget(covariant _ModuleTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.modules, widget.modules)) {
      final old = _tab;
      _tab = _createController();
      // Dispose after the frame so the old TabBar/TabBarView can detach first.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = widget.l10n;

    // watch: the badges below rebuild whenever the draft changes.
    final cubit = context.watch<RolePermissionsEditorCubit>();
    final editor = cubit.state;

    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 600;

        return _CardShell(
          child: Column(
            children: [
              TabBar(
                controller: _tab,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                labelColor: cs.primary,
                unselectedLabelColor: cs.onSurfaceVariant,
                labelStyle: tt.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: tt.labelLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                labelPadding: EdgeInsets.symmetric(
                  horizontal: compact ? 12 : 16,
                ),
                tabs: [
                  for (final c in widget.modules)
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.moduleLabel(c)),
                          if (widget.byModule[c]!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _CountBadge(
                            granted: cubit.grantedCount(widget.byModule[c]!),
                            total: widget.byModule[c]!.length,
                            hasChanges: widget.byModule[c]!.any(
                              (p) => editor.isChanged(p.id),
                            ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
              Divider(height: 1, color: cs.outlineVariant.withOpacity(0.5)),
              Expanded(
                child: TabBarView(
                  controller: _tab,
                  children: [
                    for (final c in widget.modules)
                      if (widget.byModule[c]!.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: _Placeholder(
                            text: l10n.notificationCatalogUnavailable,
                            icon: Icons.notifications_off_outlined,
                          ),
                        )
                      else
                        _ModulePage(l10n: l10n, items: widget.byModule[c]!),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int granted;
  final int total;

  /// A dot shows that this module has unsaved edits.
  final bool hasChanges;

  const _CountBadge({
    required this.granted,
    required this.total,
    required this.hasChanges,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final color = granted == total ? cs.primary : cs.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasChanges) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            '$granted/$total',
            style: tt.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── One module's page ────────────────────────────────────────────────────

class _ModulePage extends StatelessWidget {
  final RolesL10n l10n;
  final List<PermissionItem> items;

  const _ModulePage({required this.l10n, required this.items});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RolePermissionsEditorCubit>();
    // watch: rows rebuild when a checkbox / saving flag changes.
    final editor = context.watch<RolePermissionsEditorCubit>().state;

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= _kWideBreakpoint;
        final tight = box.maxWidth < 480;

        return Column(
          children: [
            _ModuleBar(l10n: l10n, items: items, tight: tight),
            if (wide) _HeaderRow(l10n: l10n),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  for (final p in items)
                    _PermissionRow(
                      item: p,
                      granted: cubit.isGranted(p.id),
                      changed: editor.isChanged(p.id),
                      required: cubit.isRequired(p.id),
                      enabled:
                          !editor.isSaving &&
                          !cubit.isRequired(p.id) &&
                          canAccess(context, 'permission.manage') &&
                          !context.read<AccessibilityBloc>().state.roles.any(
                            (r) =>
                                r.syncUuid == editor.roleUuid &&
                                r.name == 'admin',
                          ),
                      l10n: l10n,
                      wide: wide,
                      onChanged: (v) {
                        if (canEditRolePermissions(context, editor.roleUuid)) {
                          cubit.toggle(p.id, v);
                        }
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "3 of 8 selected" + Select all / Clear all for the rows of this module
/// that are currently shown (so it also respects search and filter).
class _ModuleBar extends StatelessWidget {
  final RolesL10n l10n;
  final List<PermissionItem> items;
  final bool tight;

  const _ModuleBar({
    required this.l10n,
    required this.items,
    required this.tight,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final cubit = context.watch<RolePermissionsEditorCubit>();

    final ids = [for (final p in items) p.id];
    final selected = cubit.grantedCount(items);
    final busy = cubit.state.isSaving;

    final VoidCallback? onSelect = (!busy && selected < items.length)
        ? rolePermissionAction(
            context,
            cubit.state.roleUuid,
            () => cubit.setMany(ids, true),
          )
        : null;
    final VoidCallback? onClear = (!busy && selected > 0)
        ? rolePermissionAction(
            context,
            cubit.state.roleUuid,
            () => cubit.setMany(ids, false),
          )
        : null;

    final Widget selectBtn = tight
        ? IconButton(
            tooltip: l10n.selectAll,
            visualDensity: VisualDensity.compact,
            onPressed: onSelect,
            icon: const Icon(Icons.select_all_rounded, size: 20),
          )
        : TextButton.icon(
            onPressed: onSelect,
            icon: const Icon(Icons.select_all_rounded, size: 18),
            label: Text(l10n.selectAll),
          );

    final Widget clearBtn = tight
        ? IconButton(
            tooltip: l10n.clearAll,
            visualDensity: VisualDensity.compact,
            onPressed: onClear,
            icon: const Icon(Icons.deselect_rounded, size: 20),
          )
        : TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.deselect_rounded, size: 18),
            label: Text(l10n.clearAll),
          );

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(tight ? 12 : 20, 4, 8, 4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: cs.outlineVariant.withOpacity(0.4)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.selectedOf(selected, items.length),
              style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          selectBtn,
          clearBtn,
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  final RolesL10n l10n;

  const _HeaderRow({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final style = tt.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: cs.onSurfaceVariant,
    );

    return Container(
      color: cs.surfaceContainerHighest.withOpacity(0.3),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(l10n.actionHeader, style: style)),
          Expanded(flex: 3, child: Text(l10n.permission, style: style)),
          Expanded(flex: 4, child: Text(l10n.descriptionHeader, style: style)),
          SizedBox(
            width: _kAccessColumnWidth,
            child: Center(child: Text(l10n.accessHeader, style: style)),
          ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final PermissionItem item;
  final bool granted;

  /// Differs from the saved state (tinted so unsaved edits are easy to spot).
  final bool changed;
  final bool required;
  final bool enabled;
  final RolesL10n l10n;
  final bool wide;
  final ValueChanged<bool> onChanged;

  const _PermissionRow({
    required this.item,
    required this.granted,
    required this.changed,
    required this.required,
    required this.enabled,
    required this.l10n,
    required this.wide,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final label = item.getPermissionLabel(l10n.lang);
    final description = item.getDescription(l10n.lang);
    final actionText = l10n.actionLabel(item.action);
    final border = Border(
      bottom: BorderSide(color: cs.outlineVariant.withOpacity(0.4)),
    );

    final checkbox = Checkbox(
      value: granted,
      onChanged: enabled ? (v) => onChanged(v ?? false) : null,
    );
    final accessControl = required
        ? Tooltip(
            message: l10n.requiredPermissionHint,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 16, color: cs.onSurfaceVariant),
                checkbox,
              ],
            ),
          )
        : checkbox;

    final Widget content;

    if (wide) {
      content = Container(
        decoration: BoxDecoration(border: border),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ActionBadge(action: item.action, label: actionText),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ),
            SizedBox(
              width: _kAccessColumnWidth,
              child: Center(child: accessControl),
            ),
          ],
        ),
      );
    } else {
      // Compact (phone / small tablet): icon, texts stacked, checkbox at the end.
      final color = _actionColor(context, item.action);
      content = Container(
        decoration: BoxDecoration(border: border),
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(_actionIcon(item.action), size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    actionText,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    label,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  if (description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant.withOpacity(0.8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            accessControl,
          ],
        ),
      );
    }

    // The whole row toggles, not just the small checkbox.
    return Material(
      color: changed ? cs.primary.withOpacity(0.06) : Colors.transparent,
      child: InkWell(
        onTap: enabled ? () => onChanged(!granted) : null,
        child: content,
      ),
    );
  }
}

// ── Small pieces ─────────────────────────────────────────────────────────

IconData _actionIcon(String action) {
  switch (RolesL10n.normalizeAction(action)) {
    case 'view':
      return Icons.visibility_outlined;
    case 'create':
      return Icons.add_circle_outline_rounded;
    case 'edit':
      return Icons.edit_outlined;
    case 'delete':
      return Icons.delete_outline_rounded;
    default:
      return Icons.tune_rounded;
  }
}

Color _actionColor(BuildContext context, String action) {
  final cs = Theme.of(context).colorScheme;
  return RolesL10n.normalizeAction(action) == 'delete' ? cs.error : cs.primary;
}

class _ActionBadge extends StatelessWidget {
  final String action;
  final String label;

  const _ActionBadge({required this.action, required this.label});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final color = _actionColor(context, action);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_actionIcon(action), size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: tt.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String text;
  final bool loading;
  final IconData icon;

  const _Placeholder({
    required this.text,
    this.loading = false,
    this.icon = Icons.shield_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: loading
          ? const CircularProgressIndicator()
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 28, color: cs.onSurfaceVariant),
                const SizedBox(height: 8),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
    );
  }
}
