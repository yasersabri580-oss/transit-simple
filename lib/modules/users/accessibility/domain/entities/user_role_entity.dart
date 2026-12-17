import 'package:equatable/equatable.dart';
import 'role_entity.dart';

class UserRoleEntity extends Equatable {
  final String userSyncUuid;
  final String roleSyncUuid;
  final int tenantId;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String syncUuid;
  final String syncStatus;
  final String syncAction;

  final RoleEntity? role; // populated when fetched with includes

  const UserRoleEntity({
    required this.userSyncUuid,
    required this.roleSyncUuid,
    required this.tenantId,
    this.createdAt,
    this.updatedAt,
    this.role,
    this.deletedAt,
    required this.syncUuid,
    required this.syncStatus,
    required this.syncAction,
  });

  @override
  List<Object?> get props => [
    tenantId,
    userSyncUuid,
    roleSyncUuid,
    createdAt,
    updatedAt,
    deletedAt,
    syncUuid,
    syncStatus,
    syncAction,
    role,
  ];
}
