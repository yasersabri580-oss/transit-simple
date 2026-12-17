import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import '../../domain/entities/user_role_entity.dart';
import 'role_model.dart';

// import '../../../database/app_database.dart';

class UserRoleModel extends UserRoleEntity {
  static const _unset = Object();

  const UserRoleModel({
    required super.userSyncUuid,
    required super.roleSyncUuid,
    required super.tenantId,
    super.createdAt,
    super.updatedAt,
    super.deletedAt,
    super.role,
    required super.syncUuid,
    required super.syncStatus,
    required super.syncAction,
  });

  factory UserRoleModel.fromMap(Map<String, dynamic> m) => UserRoleModel(
    userSyncUuid: m['user_uuid'] as String? ?? '',
    roleSyncUuid: m['role_uuid'] as String? ?? '',
    tenantId: m['tenant_id'] as int? ?? -1,
    createdAt: m['created_at'] as String?,
    updatedAt: m['updated_at'] as String?,
    deletedAt: m['deleted_at'] as String?,
    role: m['role'] != null
        ? RoleModel.fromMap(m['role'] as Map<String, dynamic>)
        : null,
    syncUuid: m['sync_uuid'] as String? ?? '',
    syncStatus: m['sync_status'] as String? ?? '',
    syncAction: m['sync_action'] as String? ?? 'none',
  );

  Map<String, dynamic> toMap() => {
    'user_uuid': userSyncUuid,
    'role_uuid': roleSyncUuid,
    'sync_uuid': syncUuid,
    'sync_status': syncStatus,
  };

  factory UserRoleModel.fromDrift(UserRole d) => UserRoleModel(
    userSyncUuid: d.userSyncUuid,
    roleSyncUuid: d.roleSyncUuid,
    tenantId: d.tenantId,
    createdAt: d.createdAt,
    updatedAt: d.updatedAt,
    deletedAt: d.deletedAt,
    syncUuid: d.syncUuid ?? "",
    syncStatus: d.syncStatus,
    syncAction: d.syncAction,
  );

  UserRolesCompanion toDrift() => UserRolesCompanion(
    syncAction: Value(syncAction),
    syncStatus: Value(syncStatus),
    syncUuid: Value(syncUuid),
    deletedAt: Value(deletedAt),
    userSyncUuid: Value(userSyncUuid),
    roleSyncUuid: Value(roleSyncUuid),
    tenantId: Value(tenantId),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
  );

  UserRoleModel copyWith({
    String? userSyncUuid,
    String? roleSyncUuid,
    int? tenantId,
    String? createdAt,
    String? updatedAt,
    Object? deletedAt = _unset,
    RoleModel? role,
    String? syncUuid,
    String? syncStatus,
    String? syncAction,
  }) {
    return UserRoleModel(
      userSyncUuid: userSyncUuid ?? this.userSyncUuid,
      roleSyncUuid: roleSyncUuid ?? this.roleSyncUuid,
      tenantId: tenantId ?? this.tenantId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as String?,
      role: role ?? this.role,
      syncUuid: syncUuid ?? this.syncUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAction: syncAction ?? this.syncAction,
    );
  }
}
