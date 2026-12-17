import 'package:transit/core/di/di.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/result/result.dart';
import 'package:uuid/uuid.dart';
import 'package:transit/modules/users/accessibility/data/datasource/accessbility_local_datasource.dart';
import 'package:transit/modules/users/accessibility/data/datasource/accessibility_remote_datasource.dart';
import 'package:transit/modules/users/accessibility/domain/repository/accessbility_repository.dart';

import '../../domain/entities/permission_entity.dart';
import '../../domain/entities/role_entity.dart';
import '../../domain/entities/role_permission_entity.dart';
import '../../domain/entities/user_role_entity.dart';

import '../models/role_model.dart';
import '../models/role_permission_model.dart';
import '../models/user_role_model.dart';

class AccessiblityRepositoryImpl implements AccessiblityRepository {
  final AccessiblityLocalDataSource localDataSource;
  final AccessiblityRemoteDataSource remoteDataSource;
  final Future<void> Function()? onAuthorizationChanged;
  T _confirmed<T>(ApiResult<T> result) {
    if (result.e != null ||
        ![200, 201, 204].contains(result.response.statusCode)) {
      throw StateError('access_change_not_confirmed');
    }
    return result.data as T;
  }

  Future<void> _reloadConfirmed() async {
    // Publish the current revision before access-table watchers publish rows.
    if (onAuthorizationChanged != null) {
      await onAuthorizationChanged!();
      return;
    }
    for (final row in _confirmed(await remoteDataSource.getRoles())) {
      await localDataSource.upsertRoleFromRemote(row);
    }
    for (final row in _confirmed(
      await remoteDataSource.getRolesPermissions(),
    )) {
      await localDataSource.upsertRolePermissionFromRemote(row);
    }
    for (final row in _confirmed(await remoteDataSource.getAllUserRoles())) {
      await localDataSource.upsertUserRoleFromRemote(row);
    }
  }

  Future<void> _afterCommit(
    int tenant,
    String type,
    String uuid,
    Future<void> Function() apply,
  ) => localDataSource.settleCommittedAccess(
    tenant,
    type,
    uuid,
    apply,
    _reloadConfirmed,
  );

  AccessiblityRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    this.onAuthorizationChanged,
  });
  @override
  Future<int> assignPermissionsOrRemoveToRole(
    List<RolePermissionEntity> rolePermissions,
    List<String> rolesPerUuid, {
    int? expectedRevision,
  }) async {
    List<RolePermissionModel> rolePermissionModels = rolePermissions.map((
      rolePermission,
    ) {
      return RolePermissionModel(
        roleSyncUuid: rolePermission.roleSyncUuid,
        permissionId: rolePermission.permissionId,
        tenantId: rolePermission.tenantId,
        createdAt: rolePermission.createdAt,
        updatedAt: rolePermission.updatedAt,
        deletedAt: rolePermission.deletedAt,
        syncUuid: rolePermission.syncUuid,
        syncStatus: rolePermission.syncStatus,
        syncAction: rolePermission.syncAction,
      );
    }).toList();

    {
      final tenantId = rolePermissionModels.isNotEmpty
          ? rolePermissionModels.first.tenantId
          : sl<TenantManager>().tenant!.id;
      late PermissionBatchAck ack;
      try {
        ack = await remoteDataSource.savePermissionBatch(
          [
            for (final grant in rolePermissionModels)
              grant.syncUuid.isEmpty
                  ? grant.copyWith(syncUuid: const Uuid().v4())
                  : grant,
          ],
          rolesPerUuid,
          expectedRevision ?? sl<TenantManager>().authorizationRevision,
        );
      } catch (_) {
        // A failed refresh must not mask the mutation's structured error.
        try {
          await _reloadConfirmed();
        } catch (_) {}
        rethrow;
      }
      // A committed response remains authoritative even when SQLite or a
      // subsequent GET is temporarily unavailable. Never send the batch twice.
      try {
        await localDataSource.commitPermissionBatch(
          ack,
          rolesPerUuid,
          tenantId,
        );
        await _reloadConfirmed();
      } catch (_) {
        AppLogger.warning(
          'access_committed_refresh_pending revision=${ack.revision}',
        );
      }
      return ack.revision;
    }
  }

  @override
  Future<UserRoleEntity> assignRoleToUser(UserRoleEntity userRole) async {
    final userRoleModel = UserRoleModel(
      userSyncUuid: userRole.userSyncUuid,
      roleSyncUuid: userRole.roleSyncUuid,
      tenantId: userRole.tenantId,
      createdAt: userRole.createdAt,
      updatedAt: userRole.updatedAt,
      deletedAt: userRole.deletedAt,
      role: userRole.role,
      syncUuid: userRole.syncUuid,
      syncStatus: userRole.syncStatus,
      syncAction: userRole.syncAction,
    );
    {
      await onAuthorizationChanged?.call();
      final model = userRoleModel.syncUuid.isEmpty
          ? userRoleModel.copyWith(syncUuid: const Uuid().v4())
          : userRoleModel;
      final result = _confirmed(await remoteDataSource.assignRoleToUser(model));
      await _afterCommit(
        result.tenantId,
        'user_roles',
        result.syncUuid,
        () => localDataSource.upsertUserRoleFromRemote(result),
      );
      return result;
    }
  }

  @override
  Future<RoleEntity> createRole(RoleEntity role) async {
    final roleModel = RoleModel(
      id: 0, // Will be assigned by database
      tenantId: role.tenantId,
      name: role.name,
      displayName: role.displayName,
      description: role.description,
      createdAt: role.createdAt,
      updatedAt: role.updatedAt,
      syncUuid: '', // Will be generated by local data source
      syncStatus: '',
      deletedAt: role.deletedAt,
      syncAction: '',
    );
    {
      await onAuthorizationChanged?.call();
      final result = _confirmed(
        await remoteDataSource.createRole(
          roleModel.copyWith(syncUuid: const Uuid().v4()),
        ),
      );
      await _afterCommit(
        result.tenantId,
        'roles',
        result.syncUuid,
        () => localDataSource.upsertRoleFromRemote(result),
      );
      return result;
    }
  }

  @override
  Future<void> deleteRole(String roleUuid, {int? expectedRevision}) async {
    {
      final tenantId = sl<TenantManager>().tenant!.id;
      await onAuthorizationChanged?.call();
      final result = await remoteDataSource.deleteRole(
        roleUuid,
        expectedRevision: expectedRevision,
      );
      if (result.e != null ||
          ![200, 204].contains(result.response.statusCode)) {
        throw StateError('access_change_not_confirmed');
      }
      await _afterCommit(
        tenantId,
        'roles',
        roleUuid,
        () => Future<void>.value(),
      );
      return;
    }
  }

  @override
  Future<List<UserRoleEntity>> getAllUserRoles() async {
    final local = await localDataSource.getAllUserRoles();
    return local;
  }

  @override
  Future<List<PermissionEntity>> getPermissions() async {
    final local = await localDataSource.getPermissions();
    return local;
  }

  @override
  Future<List<RoleEntity>> getRoles() async {
    final local = await localDataSource.getRoles();
    return local;
  }

  @override
  Future<List<RolePermissionEntity>> getRolesPermissions() async {
    final local = await localDataSource.getRolesPermissions();
    return local;
  }

  @override
  Future<List<UserRoleEntity>> getUserRoles(String userSyncUuid) async {
    final local = await localDataSource.getUserRoles(userSyncUuid);
    return local;
  }

  @override
  Future<void> removePermissionFromRole(String rolePermissionUuid) async {
    {
      final tenantId = sl<TenantManager>().tenant!.id;
      await onAuthorizationChanged?.call();
      final result = await remoteDataSource.removePermissionFromRole(
        rolePermissionUuid,
      );
      if (result.e != null ||
          ![200, 204].contains(result.response.statusCode)) {
        throw StateError('access_change_not_confirmed');
      }
      await _afterCommit(
        tenantId,
        'role_permissions',
        rolePermissionUuid,
        () => Future<void>.value(),
      );
      return;
    }
  }

  @override
  Future<void> removeRoleFromUser(UserRoleEntity userRole) async {
    final userRoleModel = UserRoleModel(
      userSyncUuid: userRole.userSyncUuid,
      roleSyncUuid: userRole.roleSyncUuid,
      tenantId: userRole.tenantId,
      createdAt: userRole.createdAt,
      updatedAt: userRole.updatedAt,
      deletedAt: userRole.deletedAt,
      role: userRole.role,
      syncUuid: userRole.syncUuid,
      syncStatus: userRole.syncStatus,
      syncAction: userRole.syncAction,
    );
    {
      await onAuthorizationChanged?.call();
      final result = await remoteDataSource.removeRoleFromUser(userRoleModel);
      if (result.e != null ||
          ![200, 204].contains(result.response.statusCode)) {
        throw StateError('access_change_not_confirmed');
      }
      await _afterCommit(
        userRole.tenantId,
        'user_roles',
        userRole.syncUuid,
        () => Future<void>.value(),
      );
      return;
    }
  }

  @override
  Future<RolePermissionEntity> updatePermissionFromRole(
    RolePermissionEntity rolePermission,
  ) async {
    final rolePermissionModel = RolePermissionModel(
      roleSyncUuid: rolePermission.roleSyncUuid,
      permissionId: rolePermission.permissionId,
      tenantId: rolePermission.tenantId,
      createdAt: rolePermission.createdAt,
      updatedAt: rolePermission.updatedAt,
      deletedAt: rolePermission.deletedAt,
      syncUuid: rolePermission.syncUuid,
      syncStatus: rolePermission.syncStatus,
      syncAction: rolePermission.syncAction,
    );
    {
      await onAuthorizationChanged?.call();
      final result = _confirmed(
        await remoteDataSource.updatePermissionFromRole(rolePermissionModel),
      );
      await _afterCommit(
        result.tenantId,
        'role_permissions',
        result.syncUuid,
        () => localDataSource.upsertRolePermissionFromRemote(result),
      );
      return result;
    }
  }

  @override
  Future<RoleEntity> updateRole(RoleEntity role) async {
    final roleModel = RoleModel(
      id: role.id,
      tenantId: role.tenantId,
      name: role.name,
      displayName: role.displayName,
      description: role.description,
      createdAt: role.createdAt,
      updatedAt: role.updatedAt,
      syncUuid: role.syncUuid,
      syncStatus: role.syncStatus,
      deletedAt: role.deletedAt,
      syncAction: role.syncAction,
    );
    {
      await onAuthorizationChanged?.call();
      final result = _confirmed(await remoteDataSource.updateRole(roleModel));
      await _afterCommit(
        result.tenantId,
        'roles',
        result.syncUuid,
        () => localDataSource.upsertRoleFromRemote(result),
      );
      return result;
    }
  }

  @override
  Future<UserRoleEntity> updateUserRole(UserRoleEntity userRole) async {
    final userRoleModel = UserRoleModel(
      userSyncUuid: userRole.userSyncUuid,
      roleSyncUuid: userRole.roleSyncUuid,
      tenantId: userRole.tenantId,
      createdAt: userRole.createdAt,
      updatedAt: userRole.updatedAt,
      deletedAt: userRole.deletedAt,
      role: userRole.role,
      syncUuid: userRole.syncUuid,
      syncStatus: userRole.syncStatus,
      syncAction: userRole.syncAction,
    );
    {
      await onAuthorizationChanged?.call();
      final result = _confirmed(
        await remoteDataSource.updateUserRole(userRoleModel),
      );
      await _afterCommit(
        result.tenantId,
        'user_roles',
        result.syncUuid,
        () => localDataSource.upsertUserRoleFromRemote(result),
      );
      return result;
    }
  }

  @override
  Stream<List<PermissionEntity>> watchPermissions({int? tenantId}) =>
      localDataSource.watchPermissions(tenantId: tenantId);

  @override
  Stream<List<RolePermissionEntity>> watchRolePermissions({int? tenantId}) =>
      localDataSource.watchRolePermissions(tenantId: tenantId);

  @override
  Stream<List<RoleEntity>> watchRoles({int? tenantId}) =>
      localDataSource.watchRoles(tenantId: tenantId);

  @override
  Stream<List<UserRoleEntity>> watchUserRoles({int? tenantId}) =>
      localDataSource.watchUserRoles(tenantId: tenantId);
}
