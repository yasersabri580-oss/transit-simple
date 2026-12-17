import 'package:transit/core/result/result.dart';
import 'package:transit/modules/users/accessibility/domain/repository/accessbility_repository.dart';

import '../entities/permission_entity.dart';
import '../entities/role_entity.dart';
import '../entities/role_permission_entity.dart';
import '../entities/user_role_entity.dart';

// Permissions
class GetPermissionsUseCase {
  final AccessiblityRepository _r;
  const GetPermissionsUseCase(this._r);
  Future<Result<List<PermissionEntity>>> call() async {
    try {
      return Success(await _r.getPermissions());
    } catch (e) {
      return Failure(e);
    }
  }
}

class WatchPermissionsUseCase {
  final AccessiblityRepository _r;
  const WatchPermissionsUseCase(this._r);
  Stream<List<PermissionEntity>> call({int? tenantId}) =>
      _r.watchPermissions(tenantId: tenantId);
}

// Roles
class GetRolesUseCase {
  final AccessiblityRepository _r;
  const GetRolesUseCase(this._r);
  Future<Result<List<RoleEntity>>> call() async {
    try {
      return Success(await _r.getRoles());
    } catch (e) {
      return Failure(e);
    }
  }
}

class WatchRolesUseCase {
  final AccessiblityRepository _r;
  const WatchRolesUseCase(this._r);
  Stream<List<RoleEntity>> call({int? tenantId}) =>
      _r.watchRoles(tenantId: tenantId);
}

class CreateRoleUseCase {
  final AccessiblityRepository _r;
  const CreateRoleUseCase(this._r);
  Future<Result<RoleEntity>> call(RoleEntity role) async {
    try {
      return Success(await _r.createRole(role));
    } catch (e) {
      return Failure(e);
    }
  }
}

class UpdateRoleUseCase {
  final AccessiblityRepository _r;
  const UpdateRoleUseCase(this._r);
  Future<Result<RoleEntity>> call(RoleEntity role) async {
    try {
      return Success(await _r.updateRole(role));
    } catch (e) {
      return Failure(e);
    }
  }
}

class DeleteRoleUseCase {
  final AccessiblityRepository _r;
  const DeleteRoleUseCase(this._r);
  Future<Result<void>> call(String roleUuid, {int? expectedRevision}) async {
    try {
      await _r.deleteRole(roleUuid, expectedRevision: expectedRevision);
      return const Success(null);
    } catch (e) {
      return Failure(e);
    }
  }
}

// Role Permissions
class GetRolesPermissionsUseCase {
  final AccessiblityRepository _r;
  const GetRolesPermissionsUseCase(this._r);
  Future<Result<List<RolePermissionEntity>>> call() async {
    try {
      return Success(await _r.getRolesPermissions());
    } catch (e) {
      return Failure(e);
    }
  }
}

class WatchRolePermissionsUseCase {
  final AccessiblityRepository _r;
  const WatchRolePermissionsUseCase(this._r);
  Stream<List<RolePermissionEntity>> call({int? tenantId}) =>
      _r.watchRolePermissions(tenantId: tenantId);
}

class AssignPermissionOrRemoveToRoleUseCase {
  final AccessiblityRepository _r;
  const AssignPermissionOrRemoveToRoleUseCase(this._r);
  Future<Result<int>> call(
    List<RolePermissionEntity> rolePermissions,
    List<String> rolesPerUuid, {
    int? expectedRevision,
  }) async {
    try {
      final revision = await _r.assignPermissionsOrRemoveToRole(
        rolePermissions,
        rolesPerUuid,
        expectedRevision: expectedRevision,
      );
      return Success(revision);
    } catch (e) {
      return Failure(e);
    }
  }
}

class UpdatePermissionFromRoleUseCase {
  final AccessiblityRepository _r;
  const UpdatePermissionFromRoleUseCase(this._r);
  Future<Result<RolePermissionEntity>> call(
    RolePermissionEntity rolePermission,
  ) async {
    try {
      return Success(await _r.updatePermissionFromRole(rolePermission));
    } catch (e) {
      return Failure(e);
    }
  }
}

class RemovePermissionFromRoleUseCase {
  final AccessiblityRepository _r;
  const RemovePermissionFromRoleUseCase(this._r);
  Future<Result<void>> call(String rolePermissionUuid) async {
    try {
      await _r.removePermissionFromRole(rolePermissionUuid);
      return const Success(null);
    } catch (e) {
      return Failure(e);
    }
  }
}

// User Roles
class GetUserRolesUseCase {
  final AccessiblityRepository _r;
  const GetUserRolesUseCase(this._r);
  Future<Result<List<UserRoleEntity>>> call(String userSyncUuid) async {
    try {
      return Success(await _r.getUserRoles(userSyncUuid));
    } catch (e) {
      return Failure(e);
    }
  }
}

class GetAllUserRolesUseCase {
  final AccessiblityRepository _r;
  const GetAllUserRolesUseCase(this._r);
  Future<Result<List<UserRoleEntity>>> call() async {
    try {
      return Success(await _r.getAllUserRoles());
    } catch (e) {
      return Failure(e);
    }
  }
}

class WatchUserRolesUseCase {
  final AccessiblityRepository _r;
  const WatchUserRolesUseCase(this._r);
  Stream<List<UserRoleEntity>> call({int? tenantId}) =>
      _r.watchUserRoles(tenantId: tenantId);
}

class AssignRoleToUserUseCase {
  final AccessiblityRepository _r;
  const AssignRoleToUserUseCase(this._r);
  Future<Result<UserRoleEntity>> call(UserRoleEntity userRole) async {
    try {
      return Success(await _r.assignRoleToUser(userRole));
    } catch (e) {
      return Failure(e);
    }
  }
}

class UpdateUserRoleUseCase {
  final AccessiblityRepository _r;
  const UpdateUserRoleUseCase(this._r);
  Future<Result<UserRoleEntity>> call(UserRoleEntity userRole) async {
    try {
      return Success(await _r.updateUserRole(userRole));
    } catch (e) {
      return Failure(e);
    }
  }
}

class RemoveRoleFromUserUseCase {
  final AccessiblityRepository _r;
  const RemoveRoleFromUserUseCase(this._r);
  Future<Result<void>> call(UserRoleEntity userRole) async {
    try {
      await _r.removeRoleFromUser(userRole);
      return const Success(null);
    } catch (e) {
      return Failure(e);
    }
  }
}
