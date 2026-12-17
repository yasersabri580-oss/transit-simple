import 'package:dio/dio.dart';
import 'package:transit/core/network/dio_client.dart';

class AuthSessionRecord {
  const AuthSessionRecord({
    required this.uuid,
    required this.deviceName,
    required this.platform,
    required this.createdAt,
    required this.expiresAt,
    required this.lastSeenAt,
    required this.revokedAt,
    required this.isCurrent,
    this.userUuid,
    this.userName,
    this.userEmail,
  });

  final String uuid;
  final String deviceName;
  final String platform;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? lastSeenAt;
  final DateTime? revokedAt;
  final bool isCurrent;
  final String? userUuid;
  final String? userName;
  final String? userEmail;

  bool get isActive =>
      revokedAt == null &&
      (expiresAt == null || expiresAt!.isAfter(DateTime.now()));

  factory AuthSessionRecord.fromMap(Map<String, dynamic> row) {
    DateTime? date(Object? value) => DateTime.tryParse(value?.toString() ?? '');
    String value(Object? raw) => raw?.toString().trim() ?? '';
    return AuthSessionRecord(
      uuid: value(row['sync_uuid']),
      deviceName: value(row['device_name']),
      platform: value(row['platform']),
      createdAt: date(row['created_at']),
      expiresAt: date(row['expires_at']),
      lastSeenAt: date(row['last_seen_at']),
      revokedAt: date(row['revoked_at']),
      isCurrent: row['is_current'] == true,
      userUuid: row['user_uuid']?.toString(),
      userName: row['user_name']?.toString(),
      userEmail: row['user_email']?.toString(),
    );
  }
}

class AuthSessionPage {
  const AuthSessionPage(this.sessions, this.nextOffset);
  final List<AuthSessionRecord> sessions;
  final int? nextOffset;
}

class AuthSessionsRepository {
  AuthSessionsRepository(this._client);
  final DioClient _client;

  Future<AuthSessionPage> own({int offset = 0}) =>
      _list('/auth/sessions', offset);

  Future<AuthSessionPage> tenant({int offset = 0}) =>
      _list('/admin/sessions', offset);

  Future<AuthSessionPage> _list(String path, int offset) async {
    final response = await _client.dio.get(
      path,
      queryParameters: {'limit': 30, 'offset': offset},
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from(body['data'] as Map);
    final rows = (data['sessions'] as List)
        .map(
          (value) => AuthSessionRecord.fromMap(
            Map<String, dynamic>.from(value as Map),
          ),
        )
        .toList(growable: false);
    return AuthSessionPage(rows, (data['next_offset'] as num?)?.toInt());
  }

  Future<void> revokeOwn(String uuid) async {
    await _client.dio.delete('/auth/sessions/$uuid');
  }

  Future<void> revokeOthers() async {
    await _client.dio.post('/auth/sessions/revoke-others');
  }

  Future<void> revokeTenantSession(String uuid) async {
    await _client.dio.post(
      '/admin/sessions/revoke',
      data: {'session_uuid': uuid},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }

  Future<void> revokeTenantUser(String userUuid) async {
    await _client.dio.post(
      '/admin/sessions/revoke',
      data: {'user_uuid': userUuid},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }

  Future<void> revokeCompany(String password) async {
    await _client.dio.post(
      '/admin/sessions/revoke-tenant',
      data: {'password': password, 'confirm': true},
    );
  }
}
