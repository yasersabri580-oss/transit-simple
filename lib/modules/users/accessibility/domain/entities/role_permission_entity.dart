import 'package:equatable/equatable.dart';

/// API shape: {"role_id": 2, "permission_id": 1}
class RolePermissionEntity extends Equatable {
  final int tenantId;
  final String roleSyncUuid;
  final int permissionId;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String syncUuid;
  final String syncStatus;
  final String syncAction;

  const RolePermissionEntity({
    required this.tenantId,
    required this.roleSyncUuid,
    required this.permissionId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    required this.syncUuid,
    required this.syncStatus,
    required this.syncAction,
  });

  @override
  List<Object?> get props => [
    tenantId,
    roleSyncUuid,
    permissionId,
    createdAt,
    updatedAt,
    deletedAt,
    syncUuid,
    syncStatus,
    syncAction,
  ];
}
