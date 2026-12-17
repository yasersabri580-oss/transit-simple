import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';

import '../../domain/entities/permission_entity.dart';

class PermissionModel extends PermissionEntity {
  const PermissionModel({
    required super.id,
    required super.name,
    required super.module,
    required super.action,
    super.deletedAt,
    super.displayName,
    super.createdAt,
    super.updatedAt,
    required super.syncUuid,
    required super.syncStatus,
    required super.syncAction,
  });

factory PermissionModel.fromMap(Map<String, dynamic> m) => PermissionModel(
  id: m['id'] as int? ?? 0,
  name: m['name'] as String? ?? '',
  module: m['module'] as String? ?? '',
  action: m['action'] as String? ?? '',
  displayName: m['display_name'] as String?,
  deletedAt: m['deleted_at'] as String?,
  createdAt: m['created_at'] as String?,
  updatedAt: m['updated_at'] as String?,
  syncUuid: m['sync_uuid'] as int? ?? -1,
  syncStatus: m['sync_status'] as String? ?? '',
  syncAction: m['sync_action'] as String? ?? 'none',
);

  Map<String, dynamic> toMap() => {
    'name': name,
    'module': module,
    'action': action,
    'display_name': displayName,
    'sync_uuid': syncUuid,
    'sync_status': syncStatus,
  };

  factory PermissionModel.fromDrift(Permission d) => PermissionModel(
    id: d.id,
    name: d.name,
    module: d.module,
    action: d.action,
    displayName: d.displayName,
    createdAt: d.createdAt,
    updatedAt: d.updatedAt,
    syncUuid: d.syncUuid ?? -1,
    syncStatus: d.syncStatus,
    syncAction: d.syncAction,
  );

  PermissionsCompanion toDrift() => PermissionsCompanion(
    deletedAt: Value(deletedAt),
    syncAction: Value(syncAction),
    syncStatus: Value(syncStatus),
    syncUuid: Value(syncUuid),
    id: Value(id),
    name: Value(name),
    module: Value(module),
    action: Value(action),
    displayName: Value(displayName),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
  );

  PermissionModel copyWith({
    int? id,
    String? name,
    String? module,
    String? action,
    String? deletedAt,
    String? displayName,
    String? createdAt,
    String? updatedAt,
    int? syncUuid,
    String? syncStatus,
    String? syncAction,
  }) {
    return PermissionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      module: module ?? this.module,
      action: action ?? this.action,
      deletedAt: deletedAt ?? this.deletedAt,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncUuid: syncUuid ?? this.syncUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAction: syncAction ?? this.syncAction,
    );
  }
}
