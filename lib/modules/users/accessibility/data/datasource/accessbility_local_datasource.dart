import 'package:dio/dio.dart' show DioException;
import 'dart:convert';
import 'package:transit/core/database/access_commit_store.dart';

import 'package:drift/drift.dart';
import 'package:transit/core/constants/handlers.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/core/result/result.dart';
import 'package:transit/core/sync/conflict_resolver.dart';
import 'package:transit/core/sync/sync_manager.dart';
import 'package:transit/core/sync/sync_operation.dart';
import 'package:transit/core/sync/sync_policy.dart';
import 'package:transit/core/sync/sync_status.dart';
import 'package:transit/modules/users/accessibility/data/datasource/accessibility_remote_datasource.dart';
import 'package:uuid/uuid.dart';
import '../models/permission_model.dart';
import '../models/role_model.dart';
import '../models/role_permission_model.dart';
import '../models/user_role_model.dart';

abstract class AccessiblityLocalDataSource {
  Future<void> settleCommittedAccess(
    int tenant,
    String type,
    String uuid,
    Future<void> Function() apply,
    Future<void> Function() refresh,
  );
  Future<void> commitPermissionBatch(
    PermissionBatchAck ack,
    List<String> revokes,
    int tenantId,
  );
  Future<List<PermissionModel>> getPermissions();
  Future<void> upsertPermissionsFromRemote(PermissionModel permission);

  // roles
  Future<List<RoleModel>> getRoles();
  Future<RoleModel> createRole(RoleModel role);
  Future<RoleModel> updateRole(RoleModel role);
  Future<void> deleteRole(String roleUuid);
  Future<void> upsertRoleFromRemote(RoleModel role);

  //end roles

  Future<List<RolePermissionModel>> getRolesPermissions();
  Future<void> assignPermissionsOrRemoveToRole(
    List<RolePermissionModel> rolePermissions,
    List<String> rolesPerUuid,
  );
  Future<RolePermissionModel> updatePermissionFromRole(
    RolePermissionModel rolePermission,
  );
  Future<void> upsertRolePermissionFromRemote(
    RolePermissionModel rolePermission,
  );
  Future<void> removePermissionFromRole(String rolePermissionUuid);

  // user roles
  Future<List<UserRoleModel>> getUserRoles(String userSyncUuid);
  Future<List<UserRoleModel>> getAllUserRoles();
  Future<UserRoleModel> updateUserRole(UserRoleModel userRole);
  Future<UserRoleModel> assignRoleToUser(UserRoleModel userRole);
  Future<void> removeRoleFromUser(UserRoleModel userRole);
  Future<void> removeRolesFromUser(String userSyncUuid);
  Future<void> upsertUserRoleFromRemote(UserRoleModel userRole);
  Stream<List<UserRoleModel>> watchUserRoles({int? tenantId});
  Stream<List<RolePermissionModel>> watchRolePermissions({int? tenantId});
  Stream<List<RoleModel>> watchRoles({int? tenantId});
  Stream<List<PermissionModel>> watchPermissions({int? tenantId});
}

class AccessiblityLocalDataSourceImpl implements AccessiblityLocalDataSource {
  final AppDatabase db;
  final SyncManager syncManager;
  final AccessiblityRemoteDataSource remoteDataSource;
  final _roleConflictResolver = const ConflictResolver();
  final _permissionConflictResolver = const ConflictResolver();
  final _userRoleConflictResolver = const ConflictResolver();
  final _rolePermissionConflictResolver = const ConflictResolver();
  AccessiblityLocalDataSourceImpl({
    required this.db,
    required this.syncManager,
    required this.remoteDataSource,
  }) {
    syncManager.registerHandler(Handlers.role.name, _handleRoleSync);
    syncManager.registerHandler(
      Handlers.rolePermission.name,
      _handleRolePermissionsSync,
    );
    syncManager.registerHandler(Handlers.userRole.name, _handleUserRoleSync);
  }
  @override
  Future<void> commitPermissionBatch(
    PermissionBatchAck ack,
    List<String> revokes,
    int tenantId,
  ) => db.transaction(() async {
    final now = _nowUtc();
    await db.customStatement(
      "INSERT OR IGNORE INTO access_mutation_receipts(tenant_id,revision,payload,state) VALUES(?,?,?,'acknowledged')",
      [
        tenantId,
        ack.revision,
        jsonEncode({
          'grants': ack.grants.map((r) => r.toMap()).toList(),
          'revokes': revokes,
        }),
      ],
    );
    for (final row in ack.grants) {
      await upsertRolePermissionFromRemote(row);
    }
    for (final uuid in revokes) {
      await db.customStatement(
        "UPDATE role_permissions SET deleted_at=?,sync_status='synced',sync_action='none' WHERE tenant_id=? AND sync_uuid=?",
        [now, tenantId, uuid],
      );
    }
  });

  @override
  Future<void> settleCommittedAccess(
    int tenant,
    String type,
    String uuid,
    Future<void> Function() apply,
    Future<void> Function() refresh,
  ) async {
    await AccessCommitStore.settle(db, tenant, type, uuid, apply, refresh);
  }

  String _nowUtc() => DateTime.now().toUtc().toIso8601String();

  // ── Roles ─────────────────────────────────────────────────────────────────
  @override
  Future<List<RoleModel>> getRoles() async =>
      (await (db.select(db.roles)..where((c) => c.deletedAt.isNull())).get())
          .map(RoleModel.fromDrift)
          .toList();

  @override
  Stream<List<RoleModel>> watchRoles({int? tenantId}) {
    final query = db.select(db.roles)..where((c) => c.deletedAt.isNull());
    if (tenantId != null) {
      query.where((c) => c.tenantId.equals(tenantId));
    }
    return query.watch().map((rows) => rows.map(RoleModel.fromDrift).toList());
  }

  @override
  Future<RoleModel> createRole(RoleModel role) async {
    final now = _nowUtc();
    final uuid = const Uuid().v4();
    final state = SyncPolicy.onCreate();

    await db.transaction(() async {
      await db
          .into(db.roles)
          .insert(
            RolesCompanion(
              name: Value(role.name),
              description: Value(role.description),
              displayName: Value(role.displayName),
              tenantId: Value(role.tenantId),
              syncUuid: Value(uuid),
              syncStatus: Value(state.status.value),
              syncAction: Value(state.action.value),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
            mode: InsertMode.insertOrReplace,
          );

      RoleModel model = role.copyWith(
        syncUuid: uuid,
        syncAction: state.action.value,
        syncStatus: state.status.value,
      );

      await syncManager.enqueue(
        entityType: Handlers.role.name,
        entityLocalId: uuid,
        operation: SyncAction.insert.name,
        payload: json.encode(model.toMap()),
      );
    });

    syncManager.scheduleSync();

    final row = await (db.select(
      db.roles,
    )..where((c) => c.syncUuid.equals(uuid))).getSingle();
    return RoleModel.fromDrift(row);
  }

  @override
  Future<void> deleteRole(String roleUuid) async {
    final now = _nowUtc();

    try {
      final existing = await (db.select(
        db.roles,
      )..where((c) => c.syncUuid.equals(roleUuid))).getSingle();
      final currentAction = SyncAction.fromString(existing.syncAction);

      // Fetch related rows BEFORE any delete/update so we still have their
      // own syncUuid values (needed for the syncQueue cleanup / enqueue step).
      final relatedUserRoles =
          await (db.select(db.userRoles)
                ..where((c) => c.roleSyncUuid.equals(roleUuid))
                ..where((c) => c.deletedAt.isNull()))
              .get();

      final relatedRolePermissions =
          await (db.select(db.rolePermissions)
                ..where((c) => c.roleSyncUuid.equals(roleUuid))
                ..where((c) => c.deletedAt.isNull()))
              .get();

      if (SyncPolicy.shouldHardDelete(currentAction: currentAction)) {
        await _hardDeleteRole(
          roleUuid: roleUuid,
          relatedUserRoles: relatedUserRoles,
          relatedRolePermissions: relatedRolePermissions,
        );
        return;
      }

      await _softDeleteRole(
        roleUuid: roleUuid,
        existingSyncUuid: existing.syncUuid,
        relatedUserRoles: relatedUserRoles,
        relatedRolePermissions: relatedRolePermissions,
        now: now,
      );

      syncManager.scheduleSync();
    } catch (e, st) {
      AppLogger.error(
        'RoleLocalDataSource: deleteRole failed for syncUuid=$roleUuid',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  Future<void> _hardDeleteRole({
    required String roleUuid,
    required List<UserRole> relatedUserRoles,
    required List<RolePermission> relatedRolePermissions,
  }) async {
    AppLogger.info(
      'RoleLocalDataSource: hard-deleting pending create syncUuid=$roleUuid',
    );

    await db.transaction(() async {
      // Explicit cascade — FK onDelete: cascade will also cover this,
      // but we do it manually since we need the deleted rows' own
      // syncUuids for the syncQueue cleanup below anyway.
      await (db.delete(
        db.rolePermissions,
      )..where((c) => c.roleSyncUuid.equals(roleUuid))).go();

      await (db.delete(
        db.userRoles,
      )..where((c) => c.roleSyncUuid.equals(roleUuid))).go();

      await (db.delete(
        db.roles,
      )..where((c) => c.syncUuid.equals(roleUuid))).go();

      // Collect every local id (role + its children) that might have
      // pending syncQueue rows, then clear them in one go.
      final localIdsToClear = <String>{
        roleUuid,
        ...relatedUserRoles.map((ur) => ur.syncUuid).whereType<String>(),
        ...relatedRolePermissions.map((rp) => rp.syncUuid).whereType<String>(),
      };

      if (localIdsToClear.isNotEmpty) {
        await (db.delete(db.syncQueue)
              ..where((q) => q.entityLocalId.isIn(localIdsToClear))
              ..where(
                (q) => q.entityType.isIn([
                  Handlers.role.name,
                  Handlers.userRole.name,
                  Handlers.rolePermission.name,
                ]),
              ))
            .go();
      }
    });
  }

  Future<void> _softDeleteRole({
    required String roleUuid,
    required String? existingSyncUuid,
    required List<UserRole> relatedUserRoles,
    required List<RolePermission> relatedRolePermissions,
    required String now,
  }) async {
    await db.transaction(() async {
      // Child links must be removed and queued before their parent role.
      // Role-permissions come first, followed by user-roles.
      for (final rp in relatedRolePermissions) {
        await _deleteRolePermissionRow(rp, now);
      }

      for (final ur in relatedUserRoles) {
        await _deleteUserRoleRow(ur, now);
      }

      final state = SyncPolicy.onSoftDelete();
      await (db.update(
        db.roles,
      )..where((c) => c.syncUuid.equals(roleUuid))).write(
        RolesCompanion(
          deletedAt: Value(now),
          syncStatus: Value(state.status.value),
          syncAction: Value(state.action.value),
          updatedAt: Value(now),
        ),
      );

      final roleQueueUuid = existingSyncUuid ?? roleUuid;
      await syncManager.enqueue(
        entityType: Handlers.role.name,
        entityLocalId: roleQueueUuid,
        operation: SyncAction.delete.name,
        payload: json.encode({'sync_uuid': roleUuid}),
      );
    });
  }

  @override
  Future<RoleModel> updateRole(RoleModel role) async {
    final now = _nowUtc();
    final existing = await (db.select(
      db.roles,
    )..where((c) => c.syncUuid.equals(role.syncUuid))).getSingle();
    final currentAction = SyncAction.fromString(existing.syncAction);
    final state = SyncPolicy.onUpdate(currentAction: currentAction);

    await db.transaction(() async {
      await (db.update(
        db.roles,
      )..where((c) => c.syncUuid.equals(role.syncUuid))).write(
        RolesCompanion(
          name: Value(role.name),
          description: Value(role.description),
          displayName: Value(role.displayName),
          syncStatus: Value(state.status.value),
          syncAction: Value(state.action.value),
          updatedAt: Value(now),
        ),
      );

      if (state.action == SyncAction.update) {
        final uuid = existing.syncUuid ?? const Uuid().v4();
        await syncManager.enqueue(
          entityType: Handlers.role.name,
          entityLocalId: uuid,
          operation: SyncAction.update.name,
          payload: json.encode(role.toMap()),
        );
      } else if (state.action == SyncAction.insert) {
        await syncManager.updateQueuePayload(
          entityType: Handlers.role.name,
          entityLocalId: role.syncUuid,
          operation: SyncAction.insert.name,
          payload: json.encode(role.toMap()),
        );
      }
    });

    syncManager.scheduleSync();

    final row = await (db.select(
      db.roles,
    )..where((c) => c.syncUuid.equals(role.syncUuid))).getSingle();
    AppLogger.info(
      'RoleLocalDataSource: updated role locally with sync_uuid=${role.syncUuid} and name=${role.name}',
    );
    return RoleModel.fromDrift(row);
  }

  @override
  Future<void> upsertRoleFromRemote(RoleModel role) async {
    final pushResult = SyncPolicy.onPushSuccess();

    Role? existing = await (db.select(
      db.roles,
    )..where((c) => c.syncUuid.equals(role.syncUuid))).getSingleOrNull();

    if (existing == null) {
      await db
          .into(db.roles)
          .insert(
            RolesCompanion(
              name: Value(role.name),
              description: Value(role.description),
              displayName: Value(role.displayName),
              tenantId: Value(role.tenantId),
              syncUuid: Value(role.syncUuid),
              syncStatus: Value(pushResult.status.value),
              syncAction: Value(pushResult.action.value),
              createdAt: Value(role.createdAt),
              updatedAt: Value(role.updatedAt),
              deletedAt: Value(role.deletedAt),
            ),
            mode: InsertMode.insert,
          );
      return;
    }

    final resolution = _roleConflictResolver.resolve(
      localAction: SyncAction.fromString(existing.syncAction),
      localStatus: SyncStatus.fromString(existing.syncStatus),
      localUpdatedAt: existing.updatedAt,
      serverUpdatedAt: role.updatedAt,
    );

    switch (resolution) {
      case ConflictResolution.overwriteLocal:
        await (db.update(
          db.roles,
        )..where((c) => c.id.equals(existing.id))).write(
          RolesCompanion(
            name: Value(role.name),
            description: Value(role.description),
            displayName: Value(role.displayName),
            tenantId: Value(role.tenantId),
            syncUuid: Value(role.syncUuid),
            syncStatus: Value(pushResult.status.value),
            syncAction: Value(pushResult.action.value),
            createdAt: Value(role.createdAt ?? existing.createdAt),
            updatedAt: Value(role.updatedAt ?? existing.updatedAt),
            deletedAt: Value(role.deletedAt),
          ),
        );
        if (role.deletedAt != null) {
          await (db.delete(db.syncQueue)
                ..where((q) => q.entityLocalId.equals(role.syncUuid))
                ..where((tbl) => tbl.entityType.equals(Handlers.role.name)))
              .go();
        }
      case ConflictResolution.markAsConflict:
        await (db.update(db.roles)..where((c) => c.id.equals(existing.id)))
            .write(RolesCompanion(syncStatus: Value(SyncStatus.conflict.name)));
        AppLogger.warning(
          'RoleLocalDataSource: conflict detected for uuid=${existing.syncUuid}',
        );
      case ConflictResolution.keepLocal:
        // Equal or older server rows are normal during repeated downloads.
        // Keep genuine conflict warnings, but avoid one log per unchanged row.
        break;
    }
  }

  // ── Permissions ──────────────────────────────────────────────────────────
  @override
  Future<List<PermissionModel>> getPermissions() async =>
      (await (db.select(
            db.permissions,
          )..where((p) => p.deletedAt.isNull())).get())
          .map(PermissionModel.fromDrift)
          .toList();

  @override
  Stream<List<PermissionModel>> watchPermissions({int? tenantId}) {
    final query = db.select(db.permissions)..where((c) => c.deletedAt.isNull());
    return query.watch().map(
      (rows) => rows.map(PermissionModel.fromDrift).toList(),
    );
  }

  @override
  Future<void> upsertPermissionsFromRemote(PermissionModel permission) async {
    final pushResult = SyncPolicy.onPushSuccess();

    Permission? existing = await (db.select(
      db.permissions,
    )..where((c) => c.syncUuid.equals(permission.syncUuid))).getSingleOrNull();

    if (existing == null) {
      await db
          .into(db.permissions)
          .insert(
            PermissionsCompanion(
              name: Value(permission.name),
              module: Value(permission.module),
              action: Value(permission.action),
              displayName: Value(permission.displayName),
              syncUuid: Value(permission.syncUuid),
              syncStatus: Value(pushResult.status.value),
              syncAction: Value(pushResult.action.value),
              createdAt: Value(permission.createdAt),
              deletedAt: Value(permission.deletedAt),
              updatedAt: Value(permission.updatedAt),
            ),
            mode: InsertMode.insert,
          );
      return;
    }

    final resolution = _permissionConflictResolver.resolve(
      localAction: SyncAction.fromString(existing.syncAction),
      localStatus: SyncStatus.fromString(existing.syncStatus),
      localUpdatedAt: existing.updatedAt,
      serverUpdatedAt: permission.updatedAt,
    );

    switch (resolution) {
      case ConflictResolution.overwriteLocal:
        await (db.update(
          db.permissions,
        )..where((c) => c.id.equals(existing.id))).write(
          PermissionsCompanion(
            name: Value(permission.name),
            module: Value(permission.module),
            action: Value(permission.action),
            displayName: Value(permission.displayName),
            syncUuid: Value(permission.syncUuid),
            syncStatus: Value(pushResult.status.value),
            syncAction: Value(pushResult.action.value),
            createdAt: Value(permission.createdAt ?? existing.createdAt),
            updatedAt: Value(permission.updatedAt ?? existing.updatedAt),
            deletedAt: Value(permission.deletedAt),
          ),
        );
        if (permission.deletedAt != null) {
          await (db.delete(db.syncQueue)
                ..where(
                  (q) => q.entityLocalId.equals(permission.syncUuid.toString()),
                )
                ..where(
                  (tbl) => tbl.entityType.equals(Handlers.permission.name),
                ))
              .go();
        }
      case ConflictResolution.markAsConflict:
        await (db.update(
          db.permissions,
        )..where((c) => c.id.equals(existing.id))).write(
          PermissionsCompanion(syncStatus: Value(SyncStatus.conflict.name)),
        );
        AppLogger.warning(
          'PermissionLocalDataSource: conflict detected for uuid=${existing.syncUuid}',
        );
      case ConflictResolution.keepLocal:
        // Equal or older server rows are normal during repeated downloads.
        // Keep genuine conflict warnings, but avoid one log per unchanged row.
        break;
    }
  }

  // ── User Roles ──────────────────────────────────────────────────────────────
  @override
  Future<List<UserRoleModel>> getUserRoles(String userSyncUuid) async =>
      (await (db.select(db.userRoles)
                ..where((c) => c.userSyncUuid.equals(userSyncUuid))
                ..where((c) => c.deletedAt.isNull()))
              .get())
          .map(UserRoleModel.fromDrift)
          .toList();

  @override
  Future<List<UserRoleModel>> getAllUserRoles() async =>
      (await (db.select(
            db.userRoles,
          )..where((c) => c.deletedAt.isNull())).get())
          .map(UserRoleModel.fromDrift)
          .toList();

  @override
  Stream<List<UserRoleModel>> watchUserRoles({int? tenantId}) {
    final query = db.select(db.userRoles)..where((c) => c.deletedAt.isNull());
    if (tenantId != null) {
      query.where((c) => c.tenantId.equals(tenantId));
    }
    return query.watch().map(
      (rows) => rows.map(UserRoleModel.fromDrift).toList(),
    );
  }

  @override
  Future<UserRoleModel> assignRoleToUser(UserRoleModel userRole) async {
    final now = _nowUtc();
    final uuid = const Uuid().v4();
    final state = SyncPolicy.onCreate();

    await db.transaction(() async {
      await db
          .into(db.userRoles)
          .insert(
            UserRolesCompanion(
              syncUuid: Value(uuid),
              roleSyncUuid: Value(userRole.roleSyncUuid),

              tenantId: Value(userRole.tenantId),
              userSyncUuid: Value(userRole.userSyncUuid),
              syncStatus: Value(state.status.value),
              syncAction: Value(state.action.value),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await syncManager.enqueue(
        entityType: Handlers.userRole.name,
        entityLocalId: uuid,
        operation: SyncAction.insert.name,
        payload: json.encode(
          userRole
              .copyWith(
                syncUuid: uuid,
                syncStatus: state.status.value,
                syncAction: state.action.value,
              )
              .toMap(),
        ),
      );
    });

    syncManager.scheduleSync();

    final row = await (db.select(
      db.userRoles,
    )..where((c) => c.syncUuid.equals(uuid))).getSingle();
    return UserRoleModel.fromDrift(row);
  }

  @override
  Future<UserRoleModel> updateUserRole(UserRoleModel userRole) async {
    final now = _nowUtc();
    final existing = await (db.select(
      db.userRoles,
    )..where((c) => c.syncUuid.equals(userRole.syncUuid))).getSingle();
    final currentAction = SyncAction.fromString(existing.syncAction);
    final state = SyncPolicy.onUpdate(currentAction: currentAction);

    await db.transaction(() async {
      await (db.update(
        db.userRoles,
      )..where((c) => c.syncUuid.equals(userRole.syncUuid))).write(
        UserRolesCompanion(
          syncUuid: Value(userRole.syncUuid),
          userSyncUuid: Value(userRole.userSyncUuid),
          roleSyncUuid: Value(userRole.roleSyncUuid),
          tenantId: Value(userRole.tenantId),
          syncStatus: Value(state.status.value),
          syncAction: Value(state.action.value),
          updatedAt: Value(now),
        ),
      );

      if (state.action == SyncAction.update) {
        final uuid = existing.syncUuid ?? const Uuid().v4();
        await syncManager.enqueue(
          entityType: Handlers.userRole.name,
          entityLocalId: uuid,
          operation: SyncAction.update.name,
          payload: json.encode(userRole.toMap()),
        );
      } else if (state.action == SyncAction.insert) {
        await syncManager.updateQueuePayload(
          entityType: Handlers.userRole.name,
          entityLocalId: userRole.syncUuid,
          operation: SyncAction.insert.name,
          payload: json.encode(userRole.toMap()),
        );
      }
    });

    syncManager.scheduleSync();

    final row = await (db.select(
      db.userRoles,
    )..where((c) => c.syncUuid.equals(userRole.syncUuid))).getSingle();
    AppLogger.info(
      'UserRoleLocalDataSource: updated user role locally with sync_uuid=${userRole.syncUuid}',
    );
    return UserRoleModel.fromDrift(row);
  }

  @override
  Future<void> removeRoleFromUser(UserRoleModel userRole) async {
    final now = _nowUtc();
    final existing = await (db.select(
      db.userRoles,
    )..where((c) => c.syncUuid.equals(userRole.syncUuid))).getSingle();

    await db.transaction(() async {
      await _deleteUserRoleRow(existing, now);
    });

    syncManager.scheduleSync();
  }

  @override
  Future<void> removeRolesFromUser(String userSyncUuid) async {
    final userRoles =
        await (db.select(db.userRoles)
              ..where((c) => c.userSyncUuid.equals(userSyncUuid))
              ..where((c) => c.deletedAt.isNull()))
            .get();

    if (userRoles.isEmpty) return;

    final now = _nowUtc();
    await db.transaction(() async {
      for (final userRole in userRoles) {
        await _deleteUserRoleRow(userRole, now);
      }
    });

    syncManager.scheduleSync();
  }

  Future<void> _deleteUserRoleRow(UserRole existing, String now) async {
    final uuid = existing.syncUuid;
    if (uuid == null || uuid.isEmpty) {
      throw StateError('Cannot delete a user-role without a sync UUID.');
    }

    final currentAction = SyncAction.fromString(existing.syncAction);
    if (SyncPolicy.shouldHardDelete(currentAction: currentAction)) {
      await (db.delete(
        db.userRoles,
      )..where((c) => c.syncUuid.equals(uuid))).go();
      await (db.delete(db.syncQueue)
            ..where((q) => q.entityLocalId.equals(uuid))
            ..where((q) => q.entityType.equals(Handlers.userRole.name)))
          .go();
      return;
    }

    final state = SyncPolicy.onSoftDelete();
    await (db.update(
      db.userRoles,
    )..where((c) => c.syncUuid.equals(uuid))).write(
      UserRolesCompanion(
        deletedAt: Value(now),
        syncStatus: Value(state.status.value),
        syncAction: Value(state.action.value),
        updatedAt: Value(now),
      ),
    );

    final payload = UserRoleModel.fromDrift(existing)
        .copyWith(
          syncStatus: state.status.value,
          syncAction: state.action.value,
        )
        .toMap();
    await syncManager.enqueue(
      entityType: Handlers.userRole.name,
      entityLocalId: uuid,
      operation: SyncAction.delete.name,
      payload: json.encode(payload),
    );
  }

  @override
  Future<void> upsertUserRoleFromRemote(UserRoleModel userRole) async {
    final pushResult = SyncPolicy.onPushSuccess();

    UserRole? existing = await (db.select(
      db.userRoles,
    )..where((c) => c.syncUuid.equals(userRole.syncUuid))).getSingleOrNull();

    if (existing == null) {
      await db
          .into(db.userRoles)
          .insert(
            UserRolesCompanion(
              syncUuid: Value(userRole.syncUuid),
              userSyncUuid: Value(userRole.userSyncUuid),
              roleSyncUuid: Value(userRole.roleSyncUuid),
              tenantId: Value(userRole.tenantId),
              syncStatus: Value(pushResult.status.value),
              syncAction: Value(pushResult.action.value),
              createdAt: Value(userRole.createdAt),
              updatedAt: Value(userRole.updatedAt),
              deletedAt: Value(userRole.deletedAt),
            ),
            mode: InsertMode.insert,
          );
      return;
    }

    final resolution = _userRoleConflictResolver.resolve(
      localAction: SyncAction.fromString(existing.syncAction),
      localStatus: SyncStatus.fromString(existing.syncStatus),
      localUpdatedAt: existing.updatedAt,
      serverUpdatedAt: userRole.updatedAt,
    );

    switch (resolution) {
      case ConflictResolution.overwriteLocal:
        await (db.update(
          db.userRoles,
        )..where((c) => c.syncUuid.equals(existing.syncUuid ?? "-1"))).write(
          UserRolesCompanion(
            userSyncUuid: Value(userRole.userSyncUuid),
            roleSyncUuid: Value(userRole.roleSyncUuid),
            tenantId: Value(userRole.tenantId),
            syncUuid: Value(userRole.syncUuid),
            syncStatus: Value(pushResult.status.value),
            syncAction: Value(pushResult.action.value),
            createdAt: Value(userRole.createdAt ?? existing.createdAt),
            updatedAt: Value(userRole.updatedAt ?? existing.updatedAt),
            deletedAt: Value(userRole.deletedAt),
          ),
        );
        if (userRole.deletedAt != null) {
          await (db.delete(db.syncQueue)
                ..where((q) => q.entityLocalId.equals(userRole.syncUuid))
                ..where((tbl) => tbl.entityType.equals(Handlers.userRole.name)))
              .go();
        }
      case ConflictResolution.markAsConflict:
        await (db.update(
          db.userRoles,
        )..where((c) => c.syncUuid.equals(existing.syncUuid ?? "-1"))).write(
          UserRolesCompanion(syncStatus: Value(SyncStatus.conflict.name)),
        );
        AppLogger.warning(
          'UserRoleLocalDataSource: conflict detected for uuid=${existing.syncUuid}',
        );
      case ConflictResolution.keepLocal:
        // Equal or older server rows are normal during repeated downloads.
        // Keep genuine conflict warnings, but avoid one log per unchanged row.
        break;
    }
  }

  // ── Role Permissions ───────────────────────────────────────────────────────
  @override
  Future<List<RolePermissionModel>> getRolesPermissions() async =>
      (await (db.select(
            db.rolePermissions,
          )..where((rp) => rp.deletedAt.isNull())).get())
          .map(RolePermissionModel.fromDrift)
          .toList();

  @override
  Stream<List<RolePermissionModel>> watchRolePermissions({int? tenantId}) {
    final query = db.select(db.rolePermissions)
      ..where((c) => c.deletedAt.isNull());
    if (tenantId != null) {
      query.where((c) => c.tenantId.equals(tenantId));
    }
    return query.watch().map(
      (rows) => rows.map(RolePermissionModel.fromDrift).toList(),
    );
  }

  @override
  Future<void> assignPermissionsOrRemoveToRole(
    List<RolePermissionModel> rolePermissions,
    List<String> rolesPerUuid,
  ) async {
    try {
      await db.transaction(() async {
        for (final rolePermissionUuid in rolesPerUuid) {
          final existing = await (db.select(
            db.rolePermissions,
          )..where((c) => c.syncUuid.equals(rolePermissionUuid))).getSingle();
          await _deleteRolePermissionRow(existing, _nowUtc());
        }

        for (final rolesPerToAdd in rolePermissions) {
          final now = _nowUtc();
          final uuid = const Uuid().v4();
          final state = SyncPolicy.onCreate();

          await db
              .into(db.rolePermissions)
              .insert(
                RolePermissionsCompanion(
                  roleSyncUuid: Value(rolesPerToAdd.roleSyncUuid),
                  permissionId: Value(rolesPerToAdd.permissionId),
                  tenantId: Value(rolesPerToAdd.tenantId),
                  syncUuid: Value(uuid),
                  syncStatus: Value(state.status.value),
                  syncAction: Value(state.action.value),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                ),
                mode: InsertMode.insertOrReplace,
              );
          final queuedRolePermission = rolesPerToAdd.copyWith(
            syncUuid: uuid,
            syncStatus: state.status.value,
            syncAction: state.action.value,
          );
          await syncManager.enqueue(
            entityType: Handlers.rolePermission.name,
            entityLocalId: uuid,
            operation: SyncAction.insert.name,
            payload: json.encode(queuedRolePermission.toMap()),
          );
        }
      });
    } catch (e, st) {
      AppLogger.error(
        'RolePermissionLocalDataSource: assign/remove transaction failed',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }

    syncManager.scheduleSync();
  }

  @override
  Future<RolePermissionModel> updatePermissionFromRole(
    RolePermissionModel rolePermission,
  ) async {
    final now = _nowUtc();
    final existing = await (db.select(
      db.rolePermissions,
    )..where((c) => c.syncUuid.equals(rolePermission.syncUuid))).getSingle();
    final currentAction = SyncAction.fromString(existing.syncAction);
    final state = SyncPolicy.onUpdate(currentAction: currentAction);

    await db.transaction(() async {
      await (db.update(
        db.rolePermissions,
      )..where((c) => c.syncUuid.equals(rolePermission.syncUuid))).write(
        RolePermissionsCompanion(
          roleSyncUuid: Value(rolePermission.roleSyncUuid),
          permissionId: Value(rolePermission.permissionId),
          syncStatus: Value(state.status.value),
          syncAction: Value(state.action.value),

          updatedAt: Value(now),
        ),
      );

      if (state.action == SyncAction.update) {
        final uuid = existing.syncUuid ?? const Uuid().v4();
        await syncManager.enqueue(
          entityType: Handlers.rolePermission.name,
          entityLocalId: uuid,
          operation: SyncAction.update.name,
          payload: json.encode(rolePermission.toMap()),
        );
      } else if (state.action == SyncAction.insert) {
        await syncManager.updateQueuePayload(
          entityType: Handlers.rolePermission.name,
          entityLocalId: rolePermission.syncUuid,
          operation: SyncAction.insert.name,
          payload: json.encode(rolePermission.toMap()),
        );
      }
    });

    syncManager.scheduleSync();

    final row = await (db.select(
      db.rolePermissions,
    )..where((c) => c.syncUuid.equals(rolePermission.syncUuid))).getSingle();
    AppLogger.info(
      'RolePermissionLocalDataSource: updated role permission locally with sync_uuid=${rolePermission.syncUuid}',
    );
    return RolePermissionModel.fromDrift(row);
  }

  @override
  Future<void> removePermissionFromRole(String rolePermissionUuid) async {
    final now = _nowUtc();
    final existing = await (db.select(
      db.rolePermissions,
    )..where((c) => c.syncUuid.equals(rolePermissionUuid))).getSingle();

    await db.transaction(() async {
      await _deleteRolePermissionRow(existing, now);
    });

    syncManager.scheduleSync();
  }

  Future<void> _deleteRolePermissionRow(
    RolePermission existing,
    String now,
  ) async {
    final uuid = existing.syncUuid;
    if (uuid == null || uuid.isEmpty) {
      throw StateError('Cannot delete a role-permission without a sync UUID.');
    }

    final currentAction = SyncAction.fromString(existing.syncAction);
    if (SyncPolicy.shouldHardDelete(currentAction: currentAction)) {
      await (db.delete(
        db.rolePermissions,
      )..where((c) => c.syncUuid.equals(uuid))).go();
      await (db.delete(db.syncQueue)
            ..where((q) => q.entityLocalId.equals(uuid))
            ..where((q) => q.entityType.equals(Handlers.rolePermission.name)))
          .go();
      return;
    }

    final state = SyncPolicy.onSoftDelete();
    await (db.update(
      db.rolePermissions,
    )..where((c) => c.syncUuid.equals(uuid))).write(
      RolePermissionsCompanion(
        deletedAt: Value(now),
        syncStatus: Value(state.status.value),
        syncAction: Value(state.action.value),
        updatedAt: Value(now),
      ),
    );
    await syncManager.enqueue(
      entityType: Handlers.rolePermission.name,
      entityLocalId: uuid,
      operation: SyncAction.delete.name,
      payload: json.encode({'sync_uuid': uuid}),
    );
  }

  @override
  Future<void> upsertRolePermissionFromRemote(
    RolePermissionModel rolePermission,
  ) async {
    final pushResult = SyncPolicy.onPushSuccess();

    RolePermission? existing =
        await (db.select(db.rolePermissions)
              ..where((c) => c.syncUuid.equals(rolePermission.syncUuid)))
            .getSingleOrNull();

    if (existing == null) {
      await db
          .into(db.rolePermissions)
          .insert(
            RolePermissionsCompanion(
              roleSyncUuid: Value(rolePermission.roleSyncUuid),
              permissionId: Value(rolePermission.permissionId),
              tenantId: Value(rolePermission.tenantId),
              syncUuid: Value(rolePermission.syncUuid),
              syncStatus: Value(pushResult.status.value),
              syncAction: Value(pushResult.action.value),
              createdAt: Value(rolePermission.createdAt),
              updatedAt: Value(rolePermission.updatedAt),
              deletedAt: Value(rolePermission.deletedAt),
            ),
            mode: InsertMode.insert,
          );
      return;
    }

    final resolution = _rolePermissionConflictResolver.resolve(
      localAction: SyncAction.fromString(existing.syncAction),
      localStatus: SyncStatus.fromString(existing.syncStatus),
      localUpdatedAt: existing.updatedAt,
      serverUpdatedAt: rolePermission.updatedAt,
    );

    switch (resolution) {
      case ConflictResolution.overwriteLocal:
        await (db.update(
          db.rolePermissions,
        )..where((c) => c.syncUuid.equals(existing.syncUuid ?? "-1"))).write(
          RolePermissionsCompanion(
            roleSyncUuid: Value(rolePermission.roleSyncUuid),
            permissionId: Value(rolePermission.permissionId),
            tenantId: Value(rolePermission.tenantId),
            syncUuid: Value(rolePermission.syncUuid),
            syncStatus: Value(pushResult.status.value),
            syncAction: Value(pushResult.action.value),
            createdAt: Value(rolePermission.createdAt ?? existing.createdAt),
            updatedAt: Value(rolePermission.updatedAt ?? existing.updatedAt),
            deletedAt: Value(rolePermission.deletedAt),
          ),
        );
        if (rolePermission.deletedAt != null) {
          await (db.delete(db.syncQueue)
                ..where((q) => q.entityLocalId.equals(rolePermission.syncUuid))
                ..where(
                  (tbl) => tbl.entityType.equals(Handlers.rolePermission.name),
                ))
              .go();
        }
      case ConflictResolution.markAsConflict:
        await (db.update(
          db.rolePermissions,
        )..where((c) => c.syncUuid.equals(existing.syncUuid ?? "-1"))).write(
          RolePermissionsCompanion(syncStatus: Value(SyncStatus.conflict.name)),
        );
        AppLogger.warning(
          'RolePermissionLocalDataSource: conflict detected for uuid=${existing.syncUuid}',
        );
      case ConflictResolution.keepLocal:
        // Equal or older server rows are normal during repeated downloads.
        // Keep genuine conflict warnings, but avoid one log per unchanged row.
        break;
    }
  }

  Future<void> _handleRoleSync(SyncQueueData item, SyncManager manager) async {
    // check if item exits in our entities before any sync

    final role = await (db.select(
      db.roles,
    )..where((u) => u.syncUuid.equals(item.entityLocalId))).getSingleOrNull();

    if (role == null) {
      await manager.markSynced(item.id, item.entityLocalId);
      return;
    }
    ApiResult? response;
    await db.transaction(() async {
      AppLogger.info(
        'RoleLocalDataSource: syncing ${item.operation} for ${item.entityLocalId}',
      );
      try {
        final pushResult = SyncPolicy.onPushSuccess();

        switch (SyncAction.values.byName(item.operation)) {
          case SyncAction.insert:
            final payload = json.decode(item.payload);

            response = await remoteDataSource.createRole(
              RoleModel.fromMap(payload),
            );
            await (db.update(
              db.roles,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              RolesCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
              ),
            );

            AppLogger.info(
              'RoleLocalDataSource: created role on server with id=${response?.data?.id} for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.update:
            final payload = json.decode(item.payload);

            response = await remoteDataSource.updateRole(
              RoleModel.fromMap(payload),
            );
            await (db.update(
              db.roles,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              RolesCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
                updatedAt: Value(response?.data?.updatedAt),
              ),
            );

            AppLogger.info(
              'RoleLocalDataSource: updated role on server with id=${response?.data?.id} for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.delete:
            final payload = json.decode(item.payload);
            final syncUuid = payload['sync_uuid'] as String;
            response = await remoteDataSource.deleteRole(syncUuid);
            await (db.update(
              db.roles,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              RolesCompanion(
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
              ),
            );

            AppLogger.info(
              'RoleLocalDataSource: deleted role on server with sync_uuid=$syncUuid for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.none:
            break;
        }
      } catch (e, st) {
        if (e is DioException && e.response != null) {
          response = ApiResult(data: null, response: e.response!);
        }
        AppLogger.error(
          'RoleLocalDataSource: sync failed for ${item.entityLocalId}',
          error: e,
          stackTrace: st,
        );
      }
      await manager.processResponse(item: item, response: response?.response);
    });
  }

  Future<void> _handleUserRoleSync(
    SyncQueueData item,
    SyncManager manager,
  ) async {
    // check if item exits in our entities before any sync

    final userRole = await (db.select(
      db.userRoles,
    )..where((u) => u.syncUuid.equals(item.entityLocalId))).getSingleOrNull();

    if (userRole == null) {
      await manager.markSynced(item.id, item.entityLocalId);
      return;
    }
    ApiResult? response;
    await db.transaction(() async {
      AppLogger.info(
        'UserRoleLocalDataSource: syncing ${item.operation} for ${item.entityLocalId}',
      );
      try {
        final pushResult = SyncPolicy.onPushSuccess();

        switch (SyncAction.values.byName(item.operation)) {
          case SyncAction.insert:
            final payload = json.decode(item.payload);

            response = await remoteDataSource.assignRoleToUser(
              UserRoleModel.fromMap(payload),
            );
            await (db.update(
              db.userRoles,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              UserRolesCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
              ),
            );

            AppLogger.info(
              'UserRoleLocalDataSource: created user role on server with id=${response?.data?.id} for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.update:
            final payload = json.decode(item.payload);

            response = await remoteDataSource.updateUserRole(
              UserRoleModel.fromMap(payload),
            );
            await (db.update(
              db.userRoles,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              UserRolesCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
                updatedAt: Value(response?.data?.updatedAt),
              ),
            );

            AppLogger.info(
              'UserRoleLocalDataSource: updated user role on server with id=${response?.data?.id} for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.delete:
            final payload = json.decode(item.payload);
            final syncUuid = payload['sync_uuid'] as String;
            response = await remoteDataSource.removeRoleFromUser(
              UserRoleModel.fromMap(payload),
            );
            await (db.update(
              db.userRoles,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              UserRolesCompanion(
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
              ),
            );

            AppLogger.info(
              'UserRoleLocalDataSource: deleted user role on server with sync_uuid=$syncUuid for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.none:
            break;
        }
      } catch (e, st) {
        if (e is DioException && e.response != null) {
          response = ApiResult(data: null, response: e.response!);
        }
        AppLogger.error(
          'UserRoleLocalDataSource: sync failed for ${item.entityLocalId}',
          error: e,
          stackTrace: st,
        );
      }
      await manager.processResponse(item: item, response: response?.response);
    });
  }

  Future<void> _handleRolePermissionsSync(
    SyncQueueData item,
    SyncManager manager,
  ) async {
    // check if item exits in our entities before any sync

    final rolePermission = await (db.select(
      db.rolePermissions,
    )..where((u) => u.syncUuid.equals(item.entityLocalId))).getSingleOrNull();

    if (rolePermission == null) {
      await manager.markSynced(item.id, item.entityLocalId);
      return;
    }
    ApiResult? response;
    await db.transaction(() async {
      AppLogger.info(
        'RolePermissionsLocalDataSource: syncing ${item.operation} for ${item.entityLocalId}',
      );
      try {
        final pushResult = SyncPolicy.onPushSuccess();

        switch (SyncAction.values.byName(item.operation)) {
          case SyncAction.insert:
            final payload = json.decode(item.payload);

            response = await remoteDataSource.assignPermissionToRole(
              RolePermissionModel.fromMap(payload),
            );
            await (db.update(
              db.rolePermissions,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              RolePermissionsCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
              ),
            );

            AppLogger.info(
              'RolePermissionsLocalDataSource: created role permissions on server with id=${response?.data?.id} for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.update:
            final payload = json.decode(item.payload);

            response = await remoteDataSource.updatePermissionFromRole(
              RolePermissionModel.fromMap(payload),
            );
            await (db.update(
              db.rolePermissions,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              RolePermissionsCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
                updatedAt: Value(response?.data?.updatedAt),
              ),
            );

            AppLogger.info(
              'RolePermissionsLocalDataSource: updated role permission on server with id=${response?.data?.id} for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.delete:
            final payload = json.decode(item.payload);
            final syncUuid = payload['sync_uuid'] as String;
            response = await remoteDataSource.removePermissionFromRole(
              syncUuid,
            );
            await (db.update(
              db.rolePermissions,
            )..where((c) => c.syncUuid.equals(item.entityLocalId))).write(
              RolePermissionsCompanion(
                syncStatus: Value(pushResult.status.value),
                syncAction: Value(pushResult.action.value),
              ),
            );

            AppLogger.info(
              'RolePermissionLocalDataSource: deleted role permission on server with sync_uuid=$syncUuid for local uuid=${item.entityLocalId}',
            );
            break;

          case SyncAction.none:
            break;
        }
      } catch (e, st) {
        if (e is DioException && e.response != null) {
          response = ApiResult(data: null, response: e.response!);
        }
        AppLogger.error(
          'RolePermissionLocalDataSource: sync failed for ${item.entityLocalId}',
          error: e,
          stackTrace: st,
        );
      }
      await manager.processResponse(item: item, response: response?.response);
    });
  }
}
