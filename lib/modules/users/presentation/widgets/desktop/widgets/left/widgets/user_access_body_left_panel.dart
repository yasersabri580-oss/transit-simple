import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:transit/modules/users/accessibility/presentation/access_error_message.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/permissions/permission_catalog.dart';
import 'dart:async';
import 'package:flutter/material.dart' hide SearchBarThemeData;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/modules/users/accessibility/domain/entities/role_entity.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_state.dart';
import 'package:transit/modules/users/accessibility/presentation/widgets/role_form.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/modules/users/presentation/widgets/permission_models.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/permissions_matrix.dart';
import 'package:transit/modules/users/presentation/widgets/role_permissions_controller.dart';

class AccessBody extends StatefulWidget {
  const AccessBody({super.key, this.onRoleSelected});

  final ValueChanged<String>? onRoleSelected;

  @override
  State<AccessBody> createState() => _AccessBodyState();
}

class _AccessBodyState extends State<AccessBody> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _deleting = false;
  static const _systemRoles = {'admin', 'finance', 'employee'};

  /// Role ids seen at the last sync; used to spot a newly created role.
  Set<String> _knownRoleIds = <String>{};
  bool _selectNewRole = false;

  List<RoleEntity> _tenantRoles(AccessibilityState state) {
    final tenantId = sl<TenantManager>().tenant?.id;
    if (tenantId == null) return const [];
    return state.roles
        .where((role) => role.tenantId == tenantId && role.deletedAt == null)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    // The data may already be loaded before this widget appears, in which
    // case the bloc listener below never fires.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncSelection(context.read<AccessibilityBloc>().state);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Selection ───────────────────────────────────────────────────────────

  /// Runs on bloc changes (NOT inside build). Picks a role only when needed:
  ///  * a role we just created has arrived → select it
  ///  * nothing selected / selected role no longer exists → select the first
  /// The old code re-selected the first role on every rebuild, which would
  /// undo any click as soon as the bloc emitted anything.
  void _syncSelection(AccessibilityState state) {
    if (!state.rolesLoaded) return;

    final ids = [for (final r in _tenantRoles(state)) r.syncUuid];
    final userBloc = context.read<UserUIBloc>();
    final selected = userBloc.state.selectedRoleUuid;

    String? target;
    if (_selectNewRole) {
      final added = ids.where((id) => !_knownRoleIds.contains(id));
      if (added.isNotEmpty) {
        target = added.first;
        _selectNewRole = false;
      }
    }
    if (target == null &&
        ids.isNotEmpty &&
        (selected == null || !ids.contains(selected))) {
      target = ids.first;
    }

    _knownRoleIds = ids.toSet();
    if (target != null && target != selected) {
      userBloc.add(SelectRoleEvent(target));
    }
  }

  Future<void> _select(RolesL10n l10n, String uuid) async {
    final userBloc = context.read<UserUIBloc>();
    if (userBloc.state.selectedRoleUuid == uuid) {
      widget.onRoleSelected?.call(uuid);
      return;
    }

    if (PermissionEditGuard.hasUnsavedChanges.value) {
      final discard = await _confirm(
        l10n: l10n,
        title: l10n.discardTitle,
        body: l10n.discardBody,
        confirmLabel: l10n.discard,
        cancelLabel: l10n.keepEditing,
      );
      if (!discard || !mounted) return;
    }
    userBloc.add(SelectRoleEvent(uuid));
    widget.onRoleSelected?.call(uuid);
  }

  // ── Add / edit / delete ─────────────────────────────────────────────────

  Future<void> _addRole(RolesL10n l10n) async {
    if (!canAccess(context, 'role.manage')) return;
    final roles = _tenantRoles(context.read<AccessibilityBloc>().state);
    final takenNames = {for (final r in roles) normalizeSearch(r.name)};

    final result =
        await showDialog<
          ({String name, String? displayName, String? description})
        >(
          context: context,
          builder: (_) => RoleFormDialog(l10n: l10n, takenNames: takenNames),
        );

    if (result == null || !mounted) return;

    _knownRoleIds = {for (final r in roles) r.syncUuid};
    // Jump to the new role once it shows up, unless that would throw away
    // unsaved edits on the current one.
    _selectNewRole = !PermissionEditGuard.hasUnsavedChanges.value;

    final ok = await _run(
      l10n,
      () => _dispatchCreateRole(
        result.name,
        result.displayName,
        result.description,
      ),
    );
    if (!ok) _selectNewRole = false;
  }

  Future<void> _editRole(RolesL10n l10n, RoleAccessSummary role) async {
    if (!canAccess(context, 'role.manage')) return;
    final result =
        await showDialog<
          ({String name, String? displayName, String? description})
        >(
          context: context,
          builder: (_) => RoleFormDialog(
            l10n: l10n,
            isEdit: true,
            lockName: _systemRoles.contains(role.name),
            initialName: role.name,
            initialDisplayName: role.displayName,
            initialDescription: role.description,
            takenNames: {
              for (final r in _tenantRoles(
                context.read<AccessibilityBloc>().state,
              ))
                if (r.syncUuid != role.uuid) normalizeSearch(r.name),
            },
          ),
        );
    if (result == null || !mounted) return;

    await _run(
      l10n,
      () => _dispatchUpdateRole(
        role.uuid,
        result.name,
        result.displayName,
        result.description,
      ),
    );
  }

  Future<void> _deleteRole(RolesL10n l10n, RoleAccessSummary role) async {
    if (_deleting ||
        _systemRoles.contains(role.name) ||
        !canAccess(context, 'role.manage') ||
        !canAccess(context, 'user.view')) {
      return;
    }
    _deleting = true;
    try {
      final response = await sl<DioClient>().dio.get(
        '/roles/${role.uuid}/deletion-preview',
      );
      if (!mounted) return;
      final preview = (response.data as Map)['data'] as Map;
      final assigned = (preview['assigned_users'] as List).cast<Map>();
      final serverRole = preview['role'] as Map;
      final displayName = serverRole['display_name']?.toString().trim() ?? '';
      final roleName = userDisplayRole(serverRole['name'].toString(), displayName, l10n.lang);
      final names = assigned.map((u) => u['name'].toString()).join('\n');
      final ok = await _confirm(
        l10n: l10n,
        title: l10n.deleteRole,
        body:
            '${l10n.deleteRoleBody(roleName)}\n\n'
            '${l10n.usersCount(assigned.length)}\n$names\n\n'
            '${l10n.rolePermissionCount((preview['permission_count'] as num).toInt())}\n'
            '${l10n.employeeFallback}',
        confirmLabel: l10n.actionLabel('delete'),
        cancelLabel: l10n.cancel,
        destructive: true,
      );
      if (!ok || !mounted) return;
      await _run(
        l10n,
        () => _dispatchDeleteRole(
          role.uuid,
          expectedRevision: (preview['authorization_revision'] as num).toInt(),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(accessErrorMessage(error, l10n.lang))),
        );
      }
    } finally {
      _deleting = false;
    }
  }

  Future<void> _dispatchCreateRole(
    String name,
    String? displayName,
    String? description,
  ) async {
    final tenantId = sl<TenantManager>().tenant?.id;
    if (tenantId == null || tenantId <= 0) {
      throw StateError('No active tenant');
    }
    final completion = Completer<bool>();
    context.read<AccessibilityBloc>().add(
      CreateRoleEvent(
        RoleEntity(
          id: -1,
          tenantId: tenantId,
          name: name,
          description: description,
          displayName: displayName,
          syncUuid: '',
          syncStatus: '',
          syncAction: 'insert',
        ),
        completion: completion,
      ),
    );
    if (!await completion.future) {
      throw StateError('access_change_not_confirmed');
    }
  }

  Future<void> _dispatchUpdateRole(
    String roleUuid,
    String name,
    String? displayName,
    String? description,
  ) async {
    final tenantId = sl<TenantManager>().tenant?.id;
    if (tenantId == null || tenantId <= 0) {
      throw StateError('No active tenant');
    }
    final completion = Completer<bool>();
    context.read<AccessibilityBloc>().add(
      UpdateRoleEvent(
        RoleEntity(
          id: -1,
          tenantId: tenantId,
          name: name,
          description: description,
          displayName: displayName,
          syncUuid: roleUuid,
          syncStatus: '',
          syncAction: 'update',
        ),
        completion: completion,
      ),
    );
    if (!await completion.future) {
      throw StateError('access_change_not_confirmed');
    }
  }

  Future<void> _dispatchDeleteRole(
    String roleUuid, {
    int? expectedRevision,
  }) async {
    final completion = Completer<bool>();
    context.read<AccessibilityBloc>().add(
      DeleteRoleEvent(
        roleUuid,
        completion: completion,
        expectedRevision: expectedRevision,
      ),
    );
    if (!await completion.future) {
      throw StateError('access_change_not_confirmed');
    }
  }

  // ═════════════════════════════════════════════════════════════════════════

  Future<bool> _run(RolesL10n l10n, Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await action();
      return true;
    } catch (e) {
      debugPrint('Role action failed: $e');
      if (messenger?.mounted == true) {
        messenger!.showSnackBar(
          SnackBar(content: Text(accessErrorMessage(e, l10n.lang))),
        );
      }
      return false;
    }
  }

  Future<bool> _confirm({
    required RolesL10n l10n,
    required String title,
    required String body,
    required String confirmLabel,
    required String cancelLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return Directionality(
          textDirection: l10n.textDirection,
          child: AlertDialog(
            title: Text(title),
            scrollable: true,
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(cancelLabel),
              ),
              FilledButton(
                style: destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      )
                    : null,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        );
      },
    );
    return result ?? false;
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (!canAccess(context, 'role.view')) {
      return const PermissionDeniedSurface();
    }
    final lang = context.select(
      (LanguageCubit c) => c.state.locale.languageCode,
    );
    final l10n = RolesL10n(lang);

    final selectedUuid = context.select<UserUIBloc, String?>(
      (bloc) => bloc.state.selectedRoleUuid,
    );
    return BlocConsumer<AccessibilityBloc, AccessibilityState>(
      listener: (context, state) => _syncSelection(state),
      builder: (context, state) {
        final loading =
            !state.rolesLoaded && (state.isLoading || state.roles.isNotEmpty);

        final totalPermissions = state.permissions
            .where(
              (p) => p.deletedAt == null &&
                  isTransityPermission(p.name) &&
                  (!branchPermissionNames.contains(p.name) ||
                      (sl.isRegistered<TenantManager>() && sl<TenantManager>().hasAdditionalBranches)),
            )
            .length;

        // Local, recomputed each build — no stale accumulation.
        final roles = <RoleAccessSummary>[
          if (state.rolesLoaded)
            for (final role in _tenantRoles(state))
              RoleAccessSummary(
                uuid: role.syncUuid,
                name: role.name,
                displayName: role.displayName,
                description: role.description,
                userCount: state.getUsersCountOfRole(
                  role.syncUuid,
                  userUuids: context
                      .watch<UserBloc>()
                      .state
                      .users
                      .where((user) => user.deletedAt == null)
                      .map((user) => user.syncUuid)
                      .whereType<String>()
                      .toSet(),
                ),
                permissionNames: state
                    .getPermissionNamesOfRole(role.syncUuid)
                    .map(
                      (e) =>
                          PermissionItem.from(e).getPermissionLabelSing(lang),
                    )
                    .toList(),
              ),
        ];

        final visible = _query.isEmpty
            ? roles
            : [
                for (final r in roles)
                  if (normalizeSearch(
                    '${userDisplayRole(r.name, r.displayName, l10n.lang)} ${r.roleName} ${r.name}',
                  ).contains(_query))
                    r,
              ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RolesHeader(
              l10n: l10n,
              count: roles.length,
              onAdd: loading
                  ? null
                  : permissionAction(
                      context,
                      'role.manage',
                      () => _addRole(l10n),
                    ),
            ),
            if (roles.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = normalizeSearch(v)),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.searchRoles,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.clearSearch,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
              ),
            Expanded(
              child: () {
                if (loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (roles.isEmpty) {
                  return _EmptyRoles(
                    l10n: l10n,
                    onAdd: permissionAction(
                      context,
                      'role.manage',
                      () => _addRole(l10n),
                    ),
                  );
                }
                if (visible.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.noRolesMatch,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: visible.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return _RoleCard(
                      key: ValueKey(item.uuid),
                      item: item,
                      l10n: l10n,
                      totalPermissions: totalPermissions,
                      selected: item.uuid == selectedUuid,
                      onTap: () => _select(l10n, item.uuid),
                      onEdit: () => _editRole(l10n, item),
                      onDelete: () => _deleteRole(l10n, item),
                    );
                  },
                );
              }(),
            ),
          ],
        );
      },
    );
  }
}

class RoleAccessSummary {
  final String uuid;

  /// Technical role name (`RoleEntity.name`).
  final String name;
  final String? displayName;
  final String? description;
  final int userCount;
  final List<String> permissionNames;

  const RoleAccessSummary({
    required this.uuid,
    required this.name,
    required this.displayName,
    this.description,
    required this.userCount,
    required this.permissionNames,
  });

  /// What to show: the display name if there is one, else the name.
  String get roleName {
    final d = displayName?.trim();
    return (d != null && d.isNotEmpty) ? d : name;
  }
}

// ── Header ────────────────────────────────────────────────────────────────

class _RolesHeader extends StatelessWidget {
  final RolesL10n l10n;
  final int count;
  final VoidCallback? onAdd;

  const _RolesHeader({
    required this.l10n,
    required this.count,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.rolesTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    // negative tracking breaks joined Arabic-script letters
                    letterSpacing: l10n.isRtl ? 0 : -0.3,
                  ),
                ),
                Text(
                  l10n.rolesTotal(count),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onAdd,
            style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.addRole),
          ),
        ],
      ),
    );
  }
}

class _EmptyRoles extends StatelessWidget {
  final RolesL10n l10n;
  final VoidCallback? onAdd;

  const _EmptyRoles({required this.l10n, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield_outlined, size: 28, color: cs.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              l10n.noRolesYet,
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.addRole),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Role card ─────────────────────────────────────────────────────────────

enum _RoleAction { edit, delete }

class _RoleCard extends StatelessWidget {
  final RoleAccessSummary item;
  final RolesL10n l10n;
  final int totalPermissions;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _RoleCard({
    super.key,
    required this.item,
    required this.l10n,
    required this.totalPermissions,
    required this.selected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  static const int _maxChips = 3;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final granted = item.permissionNames.length;
    final ratio = totalPermissions == 0
        ? 0.0
        : (granted / totalPermissions).clamp(0.0, 1.0);
    final more = granted - _maxChips;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: selected ? cs.primaryContainer.withOpacity(0.35) : cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? cs.primary : cs.outlineVariant.withOpacity(0.5),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (selected ? cs.primary : cs.onSurfaceVariant)
                          .withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: selected ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                userDisplayRole(item.name, item.displayName, l10n.lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (selected) _UnsavedDot(l10n: l10n),
                          ],
                        ),
                        if (canAccess(context, 'user.view') ||
                            canAccess(context, 'permission.view'))
                          Text(
                            '${canAccess(context, 'user.view') ? '${l10n.usersCount(item.userCount)} · ' : ''}'
                            '${l10n.permissionsShort(granted, totalPermissions)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (canAccess(context, 'role.manage'))
                    PopupMenuButton<_RoleAction>(
                      icon: const Icon(Icons.more_vert_rounded, size: 18),
                      padding: EdgeInsets.zero,
                      onSelected: (action) {
                        switch (action) {
                          case _RoleAction.edit:
                            onEdit();
                          case _RoleAction.delete:
                            onDelete();
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: _RoleAction.edit,
                          child: Row(
                            children: [
                              const Icon(Icons.edit_outlined, size: 18),
                              const SizedBox(width: 10),
                              Text(l10n.editRole),
                            ],
                          ),
                        ),
                        if (!{
                              'admin',
                              'finance',
                              'employee',
                            }.contains(item.name) &&
                            canAccess(context, 'user.view'))
                          PopupMenuItem(
                            value: _RoleAction.delete,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: cs.error,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.deleteRole,
                                  style: TextStyle(color: cs.error),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                ],
              ),
              if (canAccess(context, 'permission.view')) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 4,
                      backgroundColor: cs.outlineVariant.withOpacity(0.4),
                    ),
                  ),
                ),
              ],
              if (granted > 0) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final p in item.permissionNames.take(_maxChips))
                        _MiniChip(text: p),
                      if (more > 0) _MiniChip(text: l10n.moreCount(more)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String text;

  const _MiniChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Chip(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelStyle: Theme.of(context).textTheme.labelSmall,
      label: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// Small dot next to the selected role while the editor has unsaved edits.
class _UnsavedDot extends StatelessWidget {
  final RolesL10n l10n;

  const _UnsavedDot({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ValueListenableBuilder<bool>(
      valueListenable: PermissionEditGuard.hasUnsavedChanges,
      builder: (context, dirty, _) {
        if (!dirty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Tooltip(
            message: l10n.unsavedChanges,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
