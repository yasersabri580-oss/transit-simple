import '../entities/permission_entity.dart';
import '../entities/role_entity.dart';
import '../entities/role_permission_entity.dart';
import '../entities/user_role_entity.dart';

abstract class AccessiblityRepository {
  Future<List<PermissionEntity>> getPermissions();
  // roles
  Future<List<RoleEntity>> getRoles();
  Future<RoleEntity> createRole(RoleEntity role);
  Future<RoleEntity> updateRole(RoleEntity role);
  Future<void> deleteRole(String roleUuid, {int? expectedRevision});
  //end roles

  Future<List<RolePermissionEntity>> getRolesPermissions();
  Future<int> assignPermissionsOrRemoveToRole(
    List<RolePermissionEntity> rolePermissions,
    List<String> rolesPerUuid, {
    int? expectedRevision,
  });
  Future<RolePermissionEntity> updatePermissionFromRole(
    RolePermissionEntity rolePermission,
  );
  Future<void> removePermissionFromRole(String rolePermissionUuid);

  // user roles
  Future<List<UserRoleEntity>> getUserRoles(String userSyncUuid);
  Future<List<UserRoleEntity>> getAllUserRoles();
  Future<UserRoleEntity> updateUserRole(UserRoleEntity userRole);
  Future<UserRoleEntity> assignRoleToUser(UserRoleEntity userRole);
  Future<void> removeRoleFromUser(UserRoleEntity userRole);
  Stream<List<UserRoleEntity>> watchUserRoles({int? tenantId});
  Stream<List<RolePermissionEntity>> watchRolePermissions({int? tenantId});
  Stream<List<RoleEntity>> watchRoles({int? tenantId});
  Stream<List<PermissionEntity>> watchPermissions({int? tenantId});
}
