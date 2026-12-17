import 'package:transit/modules/users/domain/entity/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.id,
    required super.name,
    required super.username,
    required super.email,

    super.partyUuid,
    super.role,
    super.status,

    required super.tenantId,
    super.rawSyncStatus,
    super.rawSyncAction,
    super.syncUuid,
    super.createdAt,
    super.updatedAt,
    super.deletedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: (map['id'] as num?)?.toInt() ?? 0,
    name: map['name'] as String? ?? '',
    username: map['username'] as String? ?? '',
    email: map['email'] as String? ?? '',

    partyUuid: map['party_uuid'] as String?,
    role: map['role'] as String? ?? 'employee',
    status: map['status'] as String? ?? 'active',

    tenantId: (map['tenant_id'] as num?)?.toInt() ?? 0,
    rawSyncStatus: map['sync_status'] as String? ?? 'pending',
    rawSyncAction: map['sync_action'] as String? ?? 'none',
    syncUuid: map['sync_uuid'] as String?,
    createdAt: map['created_at'] as String?,
    updatedAt: map['updated_at'] as String?,
    deletedAt: map['deleted_at'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'username': username,
    'email': email,

    'party_uuid': partyUuid,
    'role': role,
    'status': status,
    'sync_uuid': syncUuid,
    'sync_status': rawSyncStatus,
  };
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      username: username,
      email: email,

      partyUuid: partyUuid,
      role: role,
      status: status,
      syncUuid: syncUuid,
      rawSyncStatus: rawSyncStatus,
      rawSyncAction: rawSyncAction,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      tenantId: tenantId,
    );
  }
}
