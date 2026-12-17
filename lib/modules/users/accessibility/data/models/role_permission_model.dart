import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import '../../domain/entities/role_permission_entity.dart';

// import '../../../database/app_database.dart';

/// API: {"role_id": 2, "permission_id": 1}
class RolePermissionModel extends RolePermissionEntity {
  const RolePermissionModel({
    required super.roleSyncUuid,
    required super.permissionId,
    required super.tenantId,
    super.createdAt,
    super.updatedAt,
    super.deletedAt,
    required super.syncUuid,
    required super.syncStatus,
    required super.syncAction,
  });

  factory RolePermissionModel.fromMap(Map<String, dynamic> m) =>
      RolePermissionModel(
        roleSyncUuid: m['role_uuid'] as String? ?? '',
        permissionId: m['permission_id'] as int? ?? -1,
        tenantId: m['tenant_id'] as int? ?? -1,
        createdAt: m['created_at'] as String?,
        updatedAt: m['updated_at'] as String?,
        deletedAt: m['deleted_at'] as String?,
        syncUuid: m['sync_uuid'] as String? ?? '',
        syncStatus: m['sync_status'] as String? ?? '',
        syncAction: m['sync_action'] as String? ?? 'none',
      );
  Map<String, dynamic> toMap() => {
    'role_uuid': roleSyncUuid,
    'permission_id': permissionId,
    'tenant_id': tenantId,
    'sync_uuid': syncUuid,
    'sync_status': syncStatus,
  };

  factory RolePermissionModel.fromDrift(RolePermission d) =>
      RolePermissionModel(
        roleSyncUuid: d.roleSyncUuid,
        permissionId: d.permissionId,
        tenantId: d.tenantId,
        createdAt: d.createdAt,
        updatedAt: d.updatedAt,
        deletedAt: d.deletedAt,
        syncUuid: d.syncUuid ?? "",
        syncStatus: d.syncStatus,
        syncAction: d.syncAction,
      );

  //add copywith method
  /// Sentinel so `copyWith(deletedAt: null)` actually clears the field.
  static const _unset = Object();

  RolePermissionModel copyWith({
    String? roleSyncUuid,
    int? permissionId,
    int? tenantId,
    Object? createdAt = _unset,
    Object? updatedAt = _unset,
    Object? deletedAt = _unset,
    String? syncUuid,
    String? syncStatus,
    String? syncAction,
  }) {
    return RolePermissionModel(
      roleSyncUuid: roleSyncUuid ?? this.roleSyncUuid,
      permissionId: permissionId ?? this.permissionId,
      tenantId: tenantId ?? this.tenantId,
      createdAt: identical(createdAt, _unset)
          ? this.createdAt
          : createdAt as String?,
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : updatedAt as String?,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as String?,
      syncUuid: syncUuid ?? this.syncUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAction: syncAction ?? this.syncAction,
    );
  }

  RolePermissionsCompanion toDrift() => RolePermissionsCompanion(
    tenantId: Value(tenantId),
    syncAction: Value(syncAction),
    syncStatus: Value(syncStatus),
    syncUuid: Value(syncUuid),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    roleSyncUuid: Value(roleSyncUuid),
    permissionId: Value(permissionId),
  );
}
