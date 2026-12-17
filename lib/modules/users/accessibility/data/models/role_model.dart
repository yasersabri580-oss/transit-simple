import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import '../../domain/entities/role_entity.dart';

class RoleModel extends RoleEntity {
  static const _unset = Object();

  const RoleModel({
    required super.id,
    required super.tenantId,
    required super.name,
    super.displayName,
    super.description,
    super.createdAt,
    super.updatedAt,
    required super.syncUuid,
    required super.syncStatus,
    required super.deletedAt,
    required super.syncAction,
  });

  factory RoleModel.fromMap(Map<String, dynamic> m) {
    return RoleModel(
      id: m['id'] as int? ?? -1,
      tenantId: m['tenant_id'] as int? ?? -1,
      name: m['name'] as String? ?? '',
      displayName: m['display_name'] as String?,
      description: m['description'] as String?,
      createdAt: m['created_at'] as String?,
      updatedAt: m['updated_at'] as String?,
      deletedAt: m['deleted_at'] as String?,
      syncUuid: m['sync_uuid'] as String? ?? '',
      syncStatus: m['sync_status'] as String? ?? '',
      syncAction: m['sync_action'] as String? ?? 'none',
    );
  }

  Map<String, dynamic> toMap() => {
    'sync_uuid': syncUuid,
    'name': name,
    'display_name': displayName,
    'description': description,
    'sync_status': syncStatus /* 'deleted_at': deletedAt, */,
  };

  factory RoleModel.fromDrift(Role d) => RoleModel(
    id: d.id,
    tenantId: d.tenantId,
    name: d.name,
    displayName: d.displayName,
    description: d.description,
    createdAt: d.createdAt,
    updatedAt: d.updatedAt,
    syncUuid: d.syncUuid ?? "",
    syncStatus: d.syncStatus,
    deletedAt: d.deletedAt,
    syncAction: d.syncAction,
  );

  RolesCompanion toDrift() => RolesCompanion(
    deletedAt: Value(deletedAt),
    syncAction: Value(syncAction),
    syncStatus: Value(syncStatus),
    syncUuid: Value(syncUuid),
    id: Value(id),
    tenantId: Value(tenantId),
    name: Value(name),
    displayName: Value(displayName),
    description: Value(description),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
  );

  RoleModel copyWith({
    int? id,
    int? tenantId,
    String? name,
    String? displayName,
    String? description,
    String? createdAt,
    String? updatedAt,
    String? syncUuid,
    String? syncStatus,
    Object? deletedAt = _unset,
    String? syncAction,
  }) {
    return RoleModel(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncUuid: syncUuid ?? this.syncUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as String?,
      syncAction: syncAction ?? this.syncAction,
    );
  }
}
