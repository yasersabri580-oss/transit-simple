// ignore_for_file: public_member_api_docs, sort_constructors_first

class AuthSessionEntity {
  final int? id;
  final String userUuid;
  final String token;
  final String? tokenType;
  final DateTime expiresAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AuthSessionEntity({
    this.id,
    required this.userUuid,
    required this.token,
    this.tokenType,
    required this.expiresAt,
    this.createdAt,
    this.updatedAt,
  });
}
