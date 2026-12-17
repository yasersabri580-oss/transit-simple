import 'package:dio/dio.dart';
import 'package:transit/core/network/dio_client.dart';

class UserInvitation {
  const UserInvitation({
    required this.uuid,
    required this.name,
    required this.email,
    required this.roleName,
    required this.roleCode,
    required this.status,
    required this.deliveryStatus,
    required this.createdAt,
    required this.expiresAt,
  });

  final String uuid;
  final String name;
  final String email;
  final String roleName;
  final String roleCode;
  final String status;
  final String deliveryStatus;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  factory UserInvitation.fromMap(Map<String, dynamic> row) => UserInvitation(
    uuid: row['sync_uuid']?.toString() ?? '',
    name: row['name']?.toString() ?? '',
    email: row['email']?.toString() ?? '',
    roleName: row['role_name']?.toString() ?? '',
    roleCode: row['role_code']?.toString() ?? '',
    status: row['status']?.toString() ?? '',
    deliveryStatus: row['delivery_status']?.toString() ?? '',
    createdAt: DateTime.tryParse(row['created_at']?.toString() ?? ''),
    expiresAt: DateTime.tryParse(row['expires_at']?.toString() ?? ''),
  );
}

class UserInvitationPage {
  const UserInvitationPage(this.items, this.nextOffset);
  final List<UserInvitation> items;
  final int? nextOffset;
}

class UserInviteRole {
  const UserInviteRole(this.uuid, this.name, this.displayName);
  final String uuid;
  final String name;
  final String displayName;
}

class UserInviteParty {
  const UserInviteParty(this.uuid, this.name);
  final String uuid;
  final String name;
}

class UserInvitationsRepository {
  UserInvitationsRepository(this._client);
  final DioClient _client;

  Future<UserInvitationPage> list({int offset = 0}) async {
    final response = await _client.dio.get(
      '/invitations',
      queryParameters: {'limit': 100, 'offset': offset},
    );
    final data = Map<String, dynamic>.from(
      (response.data as Map)['data'] as Map,
    );
    return UserInvitationPage(
      (data['invitations'] as List)
          .map(
            (row) =>
                UserInvitation.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList(growable: false),
      (data['next_offset'] as num?)?.toInt(),
    );
  }

  Future<List<UserInviteRole>> roles() async {
    final response = await _client.dio.get('/roles');
    final rows = (response.data as Map)['data'] as List;
    return rows
        .map((raw) => Map<String, dynamic>.from(raw as Map))
        .where((row) => row['deleted_at'] == null && row['name'] != 'admin')
        .map(
          (row) => UserInviteRole(
            row['sync_uuid'].toString(),
            row['name'].toString(),
            row['display_name']?.toString() ?? '',
          ),
        )
        .toList(growable: false);
  }

  Future<List<UserInviteParty>> parties() async {
    final response = await _client.dio.get('/parties');
    final rows = (response.data as Map)['data'] as List;
    return rows
        .map((raw) => Map<String, dynamic>.from(raw as Map))
        .where((row) => row['deleted_at'] == null && row['is_active'] == true)
        .map(
          (row) => UserInviteParty(
            row['sync_uuid'].toString(),
            row['name'].toString(),
          ),
        )
        .toList(growable: false);
  }

  Future<String> create({
    required String name,
    required String email,
    required String roleUuid,
    String? partyUuid,
    String? branchUuid,
  }) async {
    final response = await _client.dio.post(
      '/invitations',
      data: {
        'name': name.trim(),
        'email': email.trim(),
        'role_uuid': roleUuid,
        if (branchUuid != null) 'branch_uuid': branchUuid,
        if (partyUuid != null && partyUuid.isNotEmpty) 'party_uuid': partyUuid,
      },
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
    return ((response.data as Map)['data'] as Map)['delivery_status']
        .toString();
  }

  Future<String> resend(String uuid) async {
    final response = await _client.dio.post('/invitations/$uuid/resend');
    return ((response.data as Map)['data'] as Map)['delivery_status']
        .toString();
  }

  Future<void> cancel(String uuid) async {
    await _client.dio.delete('/invitations/$uuid');
  }
}
