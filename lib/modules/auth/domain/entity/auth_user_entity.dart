class AuthUserEntity {
  final int id;
  final String syncUuid;
  final String? username;
  final String? email;
  final String? phone;
  final String? name;
  final String? status;
  final String? role;
  final String? partyUuid;
  final int tenantId;
  final String? tenantSyncUuid;
  final DateTime? lastLoginAt;
  final String? syncStatus;

  const AuthUserEntity({
    required this.id,
    required this.syncUuid,
    this.username,
    this.email,
    this.phone,
    this.name,
    this.status,
    this.role,
    this.partyUuid,
    required this.tenantId,
    this.tenantSyncUuid,
    this.lastLoginAt,
    this.syncStatus,
  });
}
