import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/modules/users/accessibility/domain/entities/role_permission_entity.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_state.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/permissions_matrix.dart';
import 'package:transit/modules/users/presentation/widgets/permissions_toolbar.dart';
import 'package:transit/modules/users/presentation/widgets/role_permissions_controller.dart';
import 'package:transit/modules/users/presentation/widgets/selected_user_header.dart';

class DesktopCenterRoleAndPermissionListViewPanel extends StatefulWidget {
  const DesktopCenterRoleAndPermissionListViewPanel({super.key});

  @override
  State<DesktopCenterRoleAndPermissionListViewPanel> createState() =>
      _DesktopCenterRoleAndPermissionListViewPanelState();
}

class _DesktopCenterRoleAndPermissionListViewPanelState
    extends State<DesktopCenterRoleAndPermissionListViewPanel> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<AccessibilityBloc>();
    if (!bloc.state.permissionsLoaded && !bloc.state.isLoading) {
      bloc.add(LoadPermissionsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    // select (not read): rebuilds the panel when the language changes.
    final lang = context.select(
      (LanguageCubit c) => c.state.locale.languageCode,
    );
    final l10n = RolesL10n(lang);

    return BlocSelector<UserUIBloc, UserUIState, String?>(
      selector: (state) => state.selectedRoleUuid,
      builder: (context, roleId) {
        return LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxWidth < 600; // phones
            final useTiles = box.maxWidth >= 720; // tablets landscape / desktop
            final padding = compact
                ? const EdgeInsets.all(12)
                : const EdgeInsets.fromLTRB(24, 20, 24, 20);

            return Padding(
              padding: padding,
              // The key makes a role switch start a fresh editor (fresh draft).
              child: _RolePermissionsEditor(
                key: ValueKey(roleId),
                roleId: roleId,
                l10n: l10n,
                compact: compact,
                useTiles: useTiles,
              ),
            );
          },
        );
      },
    );
  }
}

/// Everything for one selected role: title, live stat cards, toolbar, table
/// and save bar. Owns the draft ([RolePermissionsEditorCubit]) and provides it
/// to the toolbar, the table and the save bar below it.
class _RolePermissionsEditor extends StatefulWidget {
  final String? roleId;
  final RolesL10n l10n;
  final bool compact;
  final bool useTiles;

  const _RolePermissionsEditor({
    super.key,
    this.roleId,
    required this.l10n,
    required this.compact,
    required this.useTiles,
  });

  @override
  State<_RolePermissionsEditor> createState() => _RolePermissionsEditorState();
}

class _RolePermissionsEditorState extends State<_RolePermissionsEditor> {
  late final RolePermissionsEditorCubit _c = RolePermissionsEditorCubit(
    roleUuid: widget.roleId,
    authorizationRevision: sl<TenantManager>().authorizationRevision,
  );

  StreamSubscription<RolePermissionsEditorState>? _sub;

  @override
  void initState() {
    super.initState();
    final state = context.read<AccessibilityBloc>().state;
    _c.syncSavedPermissions(
      (sl<TenantManager>().permissionIdsForRole(widget.roleId) ??
          serverGrantedIds(state, widget.roleId)),
      authorizationRevision: sl<TenantManager>().authorizationRevision,
    );
    sl<TenantManager>().addListener(_snapshotChanged);
    _sub = _c.stream.listen((s) => _reportDirty(s.isDirty));
  }

  void _snapshotChanged() {
    if (!mounted || _c.isClosed) return;
    _c.syncSavedPermissions(
      (sl<TenantManager>().permissionIdsForRole(widget.roleId) ??
          serverGrantedIds(
            context.read<AccessibilityBloc>().state,
            widget.roleId,
          )),
      authorizationRevision: sl<TenantManager>().authorizationRevision,
    );
  }

  /// Tells the roles list (left panel) whether there are unsaved edits, so it
  /// can ask before switching roles.
  bool _reportedDirty = false;

  void _reportDirty(bool dirty) {
    if (dirty == _reportedDirty) return;
    _reportedDirty = dirty;
    PermissionEditGuard.hasUnsavedChanges.value = dirty;
  }

  @override
  void dispose() {
    sl<TenantManager>().removeListener(_snapshotChanged);
    _sub?.cancel();
    if (_reportedDirty) {
      // Not synchronously: widgets listening to the guard must not rebuild
      // while the tree is being torn down.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => PermissionEditGuard.hasUnsavedChanges.value = false,
      );
    }
    _c.close();
    super.dispose();
  }

  /// The cubit may be closed if the role was switched while saving.
  void _endSaving({required bool ok}) {
    if (_c.isClosed) return;
    if (ok) {
      _c.savingSucceeded(
        authorizationRevision:
            context.read<AccessibilityBloc>().state.permissionCommitRevision ??
            sl<TenantManager>().authorizationRevision,
      );
    } else {
      _c.savingFailed();
    }
  }

  Future<void> _save() async {
    if (!canAccess(context, 'permission.manage')) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final bloc = context.read<AccessibilityBloc>();
    final l10n = widget.l10n;
    final roleId = widget.roleId;
    if (roleId == null ||
        !bloc.state.roles.any(
          (role) =>
              role.syncUuid == roleId &&
              role.deletedAt == null &&
              role.name != 'admin',
        )) {
      return;
    }

    final editor = _c.state;
    if (!editor.isDirty || editor.isSaving) return;
    // Wait for the authoritative snapshot before another batch. The previous
    // ACK may have arrived while connectivity disappeared.
    if (sl<TenantManager>().authorizationRevision <
        (editor.authorizationRevision ?? 0)) {
      return;
    }

    // Snapshot the diff before the first await.
    final grant = editor.idsToGrant; // Set<int> of permission server ids
    final revoke = editor.idsToRevoke; // Set<int> of permission server ids

    _c.savingStarted();

    try {
      final tenantId = sl<TenantManager>().tenant?.id ?? -1;
      final db = sl<AppDatabase>();

      if (tenantId == -1) {
        _endSaving(ok: false);
        messenger?.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
        return;
      }

      List<String> rolesPerToRemove = [];
      for (final id in revoke) {
        final rolePermissionUuid = await db.findRolePermission(roleId, id);
        if (rolePermissionUuid != null) {
          rolesPerToRemove.add(rolePermissionUuid);
        }
      }
      List<RolePermissionEntity> rolesPerToAdd = [];
      for (final id in grant) {
        rolesPerToAdd.add(
          RolePermissionEntity(
            tenantId: tenantId,
            roleSyncUuid: roleId,
            permissionId: id,
            syncUuid: '',
            syncStatus: 'pending',
            syncAction: 'insert',
          ),
        );
      }
      final completion = Completer<bool>();
      bloc.add(
        AssignOrRemovePermissionToRoleEvent(
          rolesPerToAdd,
          rolesPerToRemove,
          completion: completion,
          expectedRevision: editor.authorizationRevision,
        ),
      );
      final saved = await completion.future;
      _endSaving(ok: saved);
      if (!saved) {
        messenger?.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
        return;
      }
      messenger?.showSnackBar(SnackBar(content: Text(l10n.changesSaved)));
    } catch (e) {
      debugPrint('Saving role permissions failed');
      _endSaving(ok: false); // the draft is kept
      messenger?.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  Widget _buildStats(int total, int granted) {
    final l10n = widget.l10n;

    return widget.useTiles
        ? Row(
            children: [
              Expanded(
                child: DesktopStatTile(
                  icon: Icons.lock_outline_rounded,
                  color: AppSemanticColors.blue,
                  label: l10n.totalLabel,
                  value: '$total',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: DesktopStatTile(
                  icon: Icons.check_circle_outline_rounded,
                  color: AppSemanticColors.green,
                  label: l10n.grantedLabel,
                  value: '$granted',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: DesktopStatTile(
                  icon: Icons.toggle_off_outlined,
                  color: AppSemanticColors.purple,
                  label: l10n.notGrantedLabel,
                  value: '${total - granted}',
                ),
              ),
            ],
          )
        : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MiniStat(
                icon: Icons.lock_outline_rounded,
                color: AppSemanticColors.blue,
                label: l10n.totalLabel,
                value: '$total',
              ),
              _MiniStat(
                icon: Icons.check_circle_outline_rounded,
                color: AppSemanticColors.green,
                label: l10n.grantedLabel,
                value: '$granted',
              ),
              _MiniStat(
                icon: Icons.toggle_off_outlined,
                color: AppSemanticColors.purple,
                label: l10n.notGrantedLabel,
                value: '${total - granted}',
              ),
            ],
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = widget.l10n;
    final roleId = widget.roleId;
    final compact = widget.compact;

    // .value: this State owns the cubit and closes it in dispose().
    return BlocProvider<RolePermissionsEditorCubit>.value(
      value: _c,
      child: BlocConsumer<AccessibilityBloc, AccessibilityState>(
        // Keep the "saved" side of the draft in step with the bloc.
        listener: (context, state) => _c.syncSavedPermissions(
          serverGrantedIds(state, roleId),
          authorizationRevision: sl<TenantManager>().authorizationRevision,
        ),
        builder: (context, state) {
          if (roleId == null ||
              !state.roles.any(
                (role) => role.syncUuid == roleId && role.deletedAt == null,
              )) {
            return Center(child: Text(l10n.noRoleData));
          }
          final items = buildRolePermissionItems(state, roleId);
          _c.configureCatalog(items);
          final roleName = _roleLabel(state, roleId, l10n.lang) ?? l10n.rolesOverview;

          // Stat cards follow the draft, so they update as you tick boxes.
          return BlocBuilder<
            RolePermissionsEditorCubit,
            RolePermissionsEditorState
          >(
            builder: (context, editor) {
              final total = items.length;
              final granted = _c.grantedCount(items);

              return BlocSelector<UserUIBloc, UserUIState, (String?, bool)>(
                selector: (state) {
                  return (state.selectedUserUuid, state.isEditingUser);
                },
                builder: (context, selectedUserUuidAndIsEditing) {
                  UserModel? user;
                  UserRoleTag? roleTag;
                  if (selectedUserUuidAndIsEditing.$1 != null &&
                      selectedUserUuidAndIsEditing.$2) {
                    user = context.read<UserBloc>().state.getUserByUuid(
                      selectedUserUuidAndIsEditing.$1,
                    );
                    roleTag = state.getUserRoleTag(
                      selectedUserUuidAndIsEditing.$1,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Builder(
                        builder: (context) {
                          if (user == null ||
                              selectedUserUuidAndIsEditing.$1 == null ||
                              !selectedUserUuidAndIsEditing.$2) {
                            return const SizedBox.shrink();
                          }
                          return SelectedUserHeader(
                            user: user,
                            l10n: l10n,
                            compact: compact,
                            assignedRole: roleTag,
                            selectedRoleId:
                                roleId, // highlights the chip shown in the table
                            onRoleTap: (id) {},
                            availableRoles: state.roles
                                .where(
                                  (r) =>
                                      r.deletedAt == null && r.name != 'admin',
                                )
                                .toList(),
                            onRolesChanged: (ids) {},
                          );
                        },
                      ),

                      if (user == null) ...[
                        SizedBox(height: compact ? 8 : 16),
                        Text(
                          (user == null ||
                                  selectedUserUuidAndIsEditing.$1 == null ||
                                  !selectedUserUuidAndIsEditing.$2)
                              ? roleName
                              : roleTag == null
                              ? l10n.noRoleData
                              : userDisplayRole(roleTag.role.name, roleTag.role.displayName, l10n.lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            // negative tracking breaks joined Arabic-script letters
                            letterSpacing: l10n.isRtl ? 0 : -0.3,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (user == null ||
                                  selectedUserUuidAndIsEditing.$1 == null ||
                                  !selectedUserUuidAndIsEditing.$2)
                              ? l10n.permissionsGranted(granted, total)
                              : l10n.permissionsGranted(granted, total),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: theme.colorScheme.onSurface.withOpacity(
                              0.45,
                            ),
                          ),
                        ),
                      ],
                      if (!compact) ...[
                        const SizedBox(height: 16),
                        _buildStats(total, granted),
                      ],
                      SizedBox(height: compact ? 12 : 16),
                      PermissionsToolbar(l10n: l10n, items: items),
                      SizedBox(height: compact ? 10 : 14),
                      Expanded(child: PermissionsMatrixTable(roleId: roleId)),
                      SizedBox(height: compact ? 10 : 14),
                      PermissionsSaveBar(l10n: l10n, onSave: _save),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

String? _roleLabel(AccessibilityState state, String? roleId, String language) {
  if (roleId == null) return null;
  for (final r in state.roles) {
    if (r.syncUuid == roleId) {
      return userDisplayRole(r.name, r.displayName, language);
    }
  }
  return null;
}

/// Compact stat for phones, where DesktopStatTile is too wide.
class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MiniStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            value,
            style: tt.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: tt.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
