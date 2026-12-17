import 'package:transit/core/permissions/permission_catalog.dart';
import 'package:equatable/equatable.dart';
import 'package:transit/modules/users/presentation/widgets/selected_user_header.dart';
import '../../domain/entities/permission_entity.dart';
import '../../domain/entities/role_entity.dart';
import '../../domain/entities/role_permission_entity.dart';
import '../../domain/entities/user_role_entity.dart';

class AccessibilityState extends Equatable {
  final List<RoleEntity> roles;
  final List<PermissionEntity> permissions;
  final List<UserRoleEntity> userRoles;
  final List<RolePermissionEntity> rolePermissions;

  final bool rolesLoaded;
  final bool permissionsLoaded;
  final bool userRolesLoaded;
  final bool rolePermissionsLoaded;

  bool get allLoaded =>
      rolesLoaded &&
      permissionsLoaded &&
      userRolesLoaded &&
      rolePermissionsLoaded;

  // Added: lets the UI show a spinner during any in-flight operation
  // (load, create, update, delete, watch) without needing separate
  // "Loading" state classes.
  final bool isLoading;
  final int? permissionCommitRevision;

  const AccessibilityState({
    this.roles = const [],
    this.permissions = const [],
    this.userRoles = const [],
    this.rolePermissions = const [],
    this.rolesLoaded = false,
    this.permissionsLoaded = false,
    this.userRolesLoaded = false,
    this.rolePermissionsLoaded = false,
    this.isLoading = false,
    this.permissionCommitRevision,
  });

  AccessibilityState copyWith({
    List<RoleEntity>? roles,
    List<PermissionEntity>? permissions,
    List<UserRoleEntity>? userRoles,
    List<RolePermissionEntity>? rolePermissions,
    bool? rolesLoaded,
    bool? permissionsLoaded,
    bool? userRolesLoaded,
    bool? rolePermissionsLoaded,
    bool? isLoading,
    int? permissionCommitRevision,
  }) {
    return AccessibilityState(
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
      userRoles: userRoles ?? this.userRoles,
      rolePermissions: rolePermissions ?? this.rolePermissions,
      rolesLoaded: rolesLoaded ?? this.rolesLoaded,
      permissionsLoaded: permissionsLoaded ?? this.permissionsLoaded,
      userRolesLoaded: userRolesLoaded ?? this.userRolesLoaded,
      rolePermissionsLoaded:
          rolePermissionsLoaded ?? this.rolePermissionsLoaded,
      isLoading: isLoading ?? this.isLoading,
      permissionCommitRevision:
          permissionCommitRevision ?? this.permissionCommitRevision,
    );
  }

  @override
  List<Object?> get props => [
    roles,
    permissions,
    userRoles,
    rolePermissions,
    rolesLoaded,
    permissionsLoaded,
    userRolesLoaded,
    rolePermissionsLoaded,
    isLoading,
    permissionCommitRevision,
  ];

  List<String> getPermissionNamesOfRole(String roleUuid) {
    Set<String> names = {};
    for (var rolePerm in rolePermissions) {
      if (rolePerm.roleSyncUuid == roleUuid && rolePerm.deletedAt == null) {
        for (var perm in permissions) {
          if (rolePerm.permissionId == perm.id &&
              perm.deletedAt == null &&
              isTransityPermission(perm.name)) {
            names.add(perm.name);
          }
        }
      }
    }
    return names.toList();
  }

  List<UserRoleEntity> getUserRolesOfUser(String userUuid) {
    return userRoles
        .where(
          (userRole) =>
              userRole.userSyncUuid == userUuid &&
              userRole.deletedAt == null &&
              roles.any(
                (role) =>
                    role.syncUuid == userRole.roleSyncUuid &&
                    role.tenantId == userRole.tenantId &&
                    role.deletedAt == null,
              ),
        )
        .toList();
  }

  UserRoleTag? getUserRoleTag(String? userUuid) {
    if (userUuid == null) return null;
    final userRoles = getUserRolesOfUser(userUuid);
    if (userRoles.isEmpty) {
      return null;
    }
    if (!roles.any(
      (r) => r.deletedAt == null && r.syncUuid == userRoles.first.roleSyncUuid,
    )) {
      return null;
    }
    return UserRoleTag(
      userRole: userRoles.first,
      role: roles.firstWhere(
        (role) =>
            role.deletedAt == null &&
            role.syncUuid == userRoles.first.roleSyncUuid,
      ),
    );
  }

  int getUsersCountOfRole(String roleUuid, {Set<String>? userUuids}) {
    final role = roles
        .where((role) => role.syncUuid == roleUuid && role.deletedAt == null)
        .firstOrNull;
    if (role == null) return 0;
    return userRoles
        .where(
          (userRole) =>
              userRole.roleSyncUuid == roleUuid &&
              userRole.deletedAt == null &&
              userRole.tenantId == role.tenantId &&
              (userUuids == null || userUuids.contains(userRole.userSyncUuid)),
        )
        .map((relationship) => relationship.userSyncUuid)
        .toSet()
        .length;
  }
}
