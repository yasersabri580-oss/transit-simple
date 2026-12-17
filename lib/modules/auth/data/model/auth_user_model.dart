import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/database/tables/users_table.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/core/sync/sync_action.dart';
import 'package:transit/core/sync/sync_status.dart';
import 'package:transit/modules/auth/domain/entity/auth_user_entity.dart';

class AuthUserModel extends AuthUserEntity {
  const AuthUserModel({
    required super.id,
    required super.syncUuid,
    super.username,
    super.email,
    super.phone,
    super.name,
    super.status,
    super.role,
    super.partyUuid,
    required super.tenantId,
    super.tenantSyncUuid,
    super.lastLoginAt,
    super.syncStatus,
  });

  factory AuthUserModel.fromMap(Map<String, dynamic> map) {
    try {
      return AuthUserModel(
        id: AuthValues.integer(map['id']),
        syncUuid:
            AuthValues.text(map['user_uuid']) ??
            AuthValues.text(map['sync_uuid']) ??
            '',
        username: AuthValues.text(map['username']),
        email: AuthValues.text(map['email']),
        phone: AuthValues.text(map['phone']),
        name: AuthValues.text(map['name']),
        status: AuthValues.text(map['status']),
        role: AuthValues.text(map['role']),
        partyUuid: AuthValues.text(map['party_uuid']),
        tenantId: AuthValues.integer(map['tenant_id']),
        tenantSyncUuid: AuthValues.text(map['tenant_uuid']),
        lastLoginAt: AuthValues.date(map['last_login_at']),
        syncStatus: AuthValues.text(map['sync_status']),
      );
    } catch (e) {
      if (e is AuthContractFailure) rethrow;
      throw const AuthContractFailure('user');
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sync_uuid': syncUuid,
      'username': username,
      'email': email,
      'phone': phone,
      'name': name,
      'status': status,
      'role': role,
      'party_uuid': partyUuid,
      'tenant_id': tenantId,
      'tenant_uuid': tenantSyncUuid,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'sync_status': syncStatus,
    };
  }

  factory AuthUserModel.fromDrift(AppUser user) => AuthUserModel(
    id: user.id,
    syncUuid: user.syncUuid,
    username: user.username,
    email: user.email,
    phone: user.phone,
    name: user.name,
    status: user.status.name,
    role: user.role,
    partyUuid: user.partyUuid,
    tenantId: user.tenantId ?? 0,
    lastLoginAt: user.lastLoginAt,
    syncStatus: user.syncStatus.name,
  );

  UsersCompanion toCompanion() => UsersCompanion(
    id: Value(id),
    tenantId: Value(tenantId),
    name: Value(name ?? username ?? ''),
    username: Value(username),
    email: Value(email),
    phone: Value(phone),
    partyUuid: Value(partyUuid),
    role: Value(role ?? 'user'),
    status: Value(_parseStatus(status)),
    lastLoginAt: Value(lastLoginAt ?? DateTime.now()),
    syncUuid: Value(syncUuid),
    syncStatus: Value(_parseSyncStatus(syncStatus)),
    syncAction: const Value(SyncAction.none),
  );

  static UserStatus _parseStatus(String? value) => switch (value) {
    'inactive' => UserStatus.inactive,
    'blocked' => UserStatus.blocked,
    _ => UserStatus.active,
  };

  static SyncStatus _parseSyncStatus(String? value) => switch (value) {
    'failed' => SyncStatus.failed,
    'pending' => SyncStatus.pending,
    _ => SyncStatus.synced,
  };
}
