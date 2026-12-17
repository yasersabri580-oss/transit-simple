// implement AuthSessionModel class here

import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/domain/entity/auth_session_entity.dart';

class AuthSessionModel extends AuthSessionEntity {
  final String? branchUuid;
  const AuthSessionModel({
    super.id,
    this.branchUuid,
    required super.userUuid,
    required super.token,
    super.tokenType,
    required super.expiresAt,
    super.createdAt,
    super.updatedAt,
  });

  factory AuthSessionModel.fromMap(Map<String, dynamic> map) {
    try {
      return AuthSessionModel(
        id: AuthValues.integer(map['id']),
        branchUuid: AuthValues.text(map['branch_uuid']),
        userUuid: (AuthValues.text(map['user_uuid'])) ?? '',
        token: (AuthValues.text(map['token'])) ?? '',
        tokenType: (AuthValues.text(map['token_type'])) ?? 'Bearer',
        expiresAt:
            AuthValues.date(map['expires_at']) ??
            (throw const AuthContractFailure('expiry')),
        createdAt: AuthValues.date(map['created_at']),
        updatedAt: AuthValues.date(map['updated_at']),
      );
    } catch (e) {
      if (e is AuthContractFailure) rethrow;
      throw const AuthContractFailure('session');
    }
  }

  factory AuthSessionModel.fromDrift(
    AuthSession session, {
    String? branchUuid,
  }) => AuthSessionModel(
    branchUuid: branchUuid,
    id: session.id,
    userUuid: session.userUuid,
    token: session.token,
    tokenType: session.tokenType,
    expiresAt: session.expiresAt,
    createdAt: session.createdAt,
    updatedAt: session.updatedAt,
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      if (branchUuid != null) 'branch_uuid': branchUuid,
      'user_uuid': userUuid,
      'token': token,
      'token_type': tokenType ?? 'Bearer',
      'expires_at': expiresAt.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  AuthSessionsCompanion toCompanion() {
    return AuthSessionsCompanion(
      userUuid: Value(userUuid),
      token: Value(token),
      tokenType: Value(tokenType ?? 'Bearer'),
      expiresAt: Value(expiresAt),
      createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
      updatedAt: updatedAt != null ? Value(updatedAt!) : const Value.absent(),
    );
  }
}
