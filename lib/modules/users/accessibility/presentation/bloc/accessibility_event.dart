import 'dart:async';
import 'package:equatable/equatable.dart';
import '../../domain/entities/role_entity.dart';
import '../../domain/entities/role_permission_entity.dart';
import '../../domain/entities/user_role_entity.dart';

abstract class AccessibilityEvent extends Equatable {
  const AccessibilityEvent();

  @override
  List<Object?> get props => [];
}

// ── Permissions Events ─────────────────────────────────────────────────────

class LoadPermissionsEvent extends AccessibilityEvent {
  const LoadPermissionsEvent();
}

class WatchPermissionsEvent extends AccessibilityEvent {
  final int? tenantId;
  const WatchPermissionsEvent({this.tenantId});

  @override
  List<Object?> get props => [tenantId];
}

// ── Roles Events ─────────────────────────────────────────────────────────────

class LoadRolesEvent extends AccessibilityEvent {
  const LoadRolesEvent();
}

class CreateRoleEvent extends AccessibilityEvent {
  final RoleEntity role;
  final Completer<bool>? completion;
  const CreateRoleEvent(this.role, {this.completion});

  @override
  List<Object?> get props => [role];
}

class UpdateRoleEvent extends AccessibilityEvent {
  final RoleEntity role;
  final Completer<bool>? completion;
  const UpdateRoleEvent(this.role, {this.completion});

  @override
  List<Object?> get props => [role];
}

class DeleteRoleEvent extends AccessibilityEvent {
  final String roleUuid;
  final Completer<bool>? completion;
  final int? expectedRevision;
  const DeleteRoleEvent(
    this.roleUuid, {
    this.completion,
    this.expectedRevision,
  });

  @override
  List<Object?> get props => [roleUuid];
}

class WatchRolesEvent extends AccessibilityEvent {
  final int? tenantId;
  const WatchRolesEvent({this.tenantId});

  @override
  List<Object?> get props => [tenantId];
}

// ── Role Permissions Events ─────────────────────────────────────────────────

class LoadRolesPermissionsEvent extends AccessibilityEvent {
  const LoadRolesPermissionsEvent();
}

class AssignOrRemovePermissionToRoleEvent extends AccessibilityEvent {
  final List<RolePermissionEntity> rolePermissions;
  final List<String> rolePermissionsUuid;
  final Completer<bool>? completion;
  final int? expectedRevision;
  const AssignOrRemovePermissionToRoleEvent(
    this.rolePermissions,
    this.rolePermissionsUuid, {
    this.completion,
    this.expectedRevision,
  });

  @override
  List<Object?> get props => [rolePermissions, rolePermissionsUuid];
}

class UpdatePermissionFromRoleEvent extends AccessibilityEvent {
  final RolePermissionEntity rolePermission;
  const UpdatePermissionFromRoleEvent(this.rolePermission);

  @override
  List<Object?> get props => [rolePermission];
}

class RemovePermissionFromRoleEvent extends AccessibilityEvent {
  final String rolePermissionUuid;
  const RemovePermissionFromRoleEvent(this.rolePermissionUuid);

  @override
  List<Object?> get props => [rolePermissionUuid];
}

class WatchRolePermissionsEvent extends AccessibilityEvent {
  final int? tenantId;
  const WatchRolePermissionsEvent({this.tenantId});

  @override
  List<Object?> get props => [tenantId];
}

// ── User Roles Events ───────────────────────────────────────────────────────

class GetUserRolesEvent extends AccessibilityEvent {
  final String userSyncUuid;
  const GetUserRolesEvent(this.userSyncUuid);

  @override
  List<Object?> get props => [userSyncUuid];
}

class GetAllUserRolesEvent extends AccessibilityEvent {
  const GetAllUserRolesEvent();
}

class AssignRoleToUserEvent extends AccessibilityEvent {
  final UserRoleEntity userRole;
  const AssignRoleToUserEvent(this.userRole);

  @override
  List<Object?> get props => [userRole];
}

class UpdateUserRoleEvent extends AccessibilityEvent {
  final UserRoleEntity userRole;
  const UpdateUserRoleEvent(this.userRole);

  @override
  List<Object?> get props => [userRole];
}

class RemoveRoleFromUserEvent extends AccessibilityEvent {
  final UserRoleEntity userRole;
  const RemoveRoleFromUserEvent(this.userRole);

  @override
  List<Object?> get props => [userRole];
}

class WatchUserRolesEvent extends AccessibilityEvent {
  final int? tenantId;
  const WatchUserRolesEvent({this.tenantId});

  @override
  List<Object?> get props => [tenantId];
}
