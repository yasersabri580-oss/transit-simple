import 'package:dio/dio.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/network/safe_parse.dart';
import 'package:transit/core/result/result.dart';
import '../models/permission_model.dart';
import '../models/role_model.dart';
import '../models/role_permission_model.dart';
import '../models/user_role_model.dart';

class PermissionBatchAck {
  final int revision;
  final List<RolePermissionModel> grants;
  const PermissionBatchAck(this.revision, this.grants);
}

abstract class AccessiblityRemoteDataSource {
  Future<PermissionBatchAck> savePermissionBatch(
    List<RolePermissionModel> grants,
    List<String> revokes,
    int revision,
  );
  Future<ApiResult<List<PermissionModel>>> getPermissions();
  // roles
  Future<ApiResult<List<RoleModel>>> getRoles();
  Future<ApiResult<RoleModel>> createRole(RoleModel role);
  Future<ApiResult<RoleModel>> updateRole(RoleModel role);
  Future<ApiResult<void>> deleteRole(String roleUuid, {int? expectedRevision});
  //end roles

  Future<ApiResult<List<RolePermissionModel>>> getRolesPermissions();
  Future<ApiResult<RolePermissionModel>> assignPermissionToRole(
    RolePermissionModel rolePermission,
  );
  Future<ApiResult<RolePermissionModel>> updatePermissionFromRole(
    RolePermissionModel rolePermission,
  );
  Future<ApiResult<void>> removePermissionFromRole(String rolePermissionUuid);

  // user roles
  Future<ApiResult<List<UserRoleModel>>> getUserRoles(String userSyncUuid);
  Future<ApiResult<List<UserRoleModel>>> getAllUserRoles();
  Future<ApiResult<UserRoleModel>> updateUserRole(UserRoleModel userRole);
  Future<ApiResult<UserRoleModel>> assignRoleToUser(UserRoleModel userRole);
  Future<ApiResult<void>> removeRoleFromUser(UserRoleModel userRole);
}

class AccessiblityRemoteDataSourceImpl implements AccessiblityRemoteDataSource {
  final DioClient dioClient;
  AccessiblityRemoteDataSourceImpl(this.dioClient);

  @override
  Future<PermissionBatchAck> savePermissionBatch(
    List<RolePermissionModel> grants,
    List<String> revokes,
    int revision,
  ) async {
    final response = await dioClient.dio.post(
      '/role-permissions/batch',
      options: Options(extra: {'authorizationRevision': revision}),
      data: {
        'expected_revision': revision,
        'grants': [for (final grant in grants) grant.toMap()],
        'revokes': revokes,
      },
    );
    if (response.statusCode != 200) {
      throw StateError('access_change_not_confirmed');
    }
    final body = response.data;
    if (body is! Map ||
        body['success'] != true ||
        body['authorization_revision'] is! num ||
        (body['authorization_revision'] as num) <= 0 ||
        (body['authorization_revision'] as num).toInt() !=
            body['authorization_revision'] ||
        (body['authorization_revision'] as num) < revision ||
        body['data'] is! List) {
      throw StateError('access_ack_contract_invalid');
    }
    final rows = (body['data'] as List).whereType<Map>().toList();
    final identity = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (rows.length != grants.length ||
        rows.map((r) => r['sync_uuid']).toSet().length != rows.length ||
        rows.any(
          (r) =>
              r['sync_uuid'] is! String ||
              !identity.hasMatch(r['sync_uuid'] as String) ||
              r['created_at'] is! String ||
              DateTime.tryParse(r['created_at'] as String) == null ||
              r['updated_at'] is! String ||
              DateTime.tryParse(r['updated_at'] as String) == null,
        ) ||
        grants.any(
          (grant) => !rows.any(
            (row) =>
                row['role_uuid'] == grant.roleSyncUuid &&
                row['permission_id'] == grant.permissionId &&
                row['tenant_id'] == grant.tenantId &&
                row['deleted_at'] == null,
          ),
        )) {
      throw StateError('access_ack_contract_invalid');
    }
    return PermissionBatchAck(
      (body['authorization_revision'] as num).toInt(),
      rows
          .map(
            (row) =>
                RolePermissionModel.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(),
    );
  }

  @override
  Future<ApiResult<List<PermissionModel>>> getPermissions() async {
    final response = await dioClient.dio.get('/permissions');
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      final data = response.data;
      final List<dynamic> list = data is List
          ? data
          : (data['data'] as List? ?? []);

      return ApiResult(
        data: list
            .map(
              (e) => safeParse(
                'PermissionModel',
                e as Map<String, dynamic>,
                PermissionModel.fromMap,
                requestId: requestId,
              ),
            )
            .toList(),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: [],
      e: Exception(
        'Failed to fetch permissions (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<List<RolePermissionModel>>> getRolesPermissions() async {
    final response = await dioClient.dio.get('/role-permissions');
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      final data = response.data;
      final List<dynamic> list = data is List
          ? data
          : (data['data'] as List? ?? []);
      return ApiResult(
        data: list
            .map(
              (e) => safeParse(
                'RolePermissionModel',
                e as Map<String, dynamic>,
                RolePermissionModel.fromMap,
                requestId: requestId,
              ),
            )
            .toList(),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: [],
      e: Exception(
        'Failed to fetch role permissions (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<RolePermissionModel>> assignPermissionToRole(
    RolePermissionModel rolePermission,
  ) async {
    final response = await dioClient.dio.post(
      '/role-permissions',
      data: rolePermission.toMap(),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> payload = response.data as Map<String, dynamic>;
      if (payload['data'] is Map<String, dynamic>) {
        payload = payload['data'] as Map<String, dynamic>;
      }
      return ApiResult(
        data: RolePermissionModel.fromMap(payload),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception(
        'Failed to assign permission (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<RolePermissionModel>> updatePermissionFromRole(
    RolePermissionModel rolePermission,
  ) async {
    final response = await dioClient.dio.put(
      '/role-permissions/${rolePermission.syncUuid}',
      data: rolePermission.toMap(),
    );
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      Map<String, dynamic> payload = response.data as Map<String, dynamic>;
      if (payload['data'] is Map<String, dynamic>) {
        payload = payload['data'] as Map<String, dynamic>;
      }
      return ApiResult(
        data: safeParse(
          'RolePermissionModel',
          payload,
          RolePermissionModel.fromMap,
          requestId: requestId,
        ),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception(
        'Failed to update  role permission (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<void>> removePermissionFromRole(
    String rolePermissionUuid,
  ) async {
    final response = await dioClient.dio.delete(
      '/role-permissions/$rolePermissionUuid',
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return ApiResult(response: response, data: null);
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception(
        'Failed to remove role permission (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<List<UserRoleModel>>> getAllUserRoles() async {
    final response = await dioClient.dio.get('/user-roles');
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      final data = response.data;
      final List<dynamic> list = data is List
          ? data
          : (data['data'] as List? ?? []);
      return ApiResult(
        data: list
            .map(
              (e) => safeParse(
                'UserRoleModel',
                e as Map<String, dynamic>,
                UserRoleModel.fromMap,
                requestId: requestId,
              ),
            )
            .toList(),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: [],
      e: Exception(
        'Failed to fetch user roles (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<List<UserRoleModel>>> getUserRoles(
    String userSyncUuid,
  ) async {
    final all = await getAllUserRoles();
    return ApiResult(
      data: all.data
          ?.where((r) => r.userSyncUuid == userSyncUuid && r.deletedAt == null)
          .toList(),
      response: all.response,
      e: all.e,
    );
  }

  @override
  Future<ApiResult<UserRoleModel>> assignRoleToUser(
    UserRoleModel userRole,
  ) async {
    final response = await dioClient.dio.post(
      '/user-roles',
      data: userRole.toMap(),
    );
    final requestId = response.requestOptions.extra['requestId'] as String?;
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> payload = response.data as Map<String, dynamic>;
      if (payload['data'] is Map<String, dynamic>) {
        payload = payload['data'] as Map<String, dynamic>;
      }
      return ApiResult(
        data: safeParse(
          'UserRoleModel',
          payload,
          UserRoleModel.fromMap,
          requestId: requestId,
        ),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception('Failed to assign role (status ${response.statusCode})'),
    );
  }

  @override
  Future<ApiResult<void>> removeRoleFromUser(UserRoleModel userRole) async {
    final response = await dioClient.dio.delete(
      '/user-roles/${userRole.syncUuid}',
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return ApiResult(response: response, data: null);
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception('Failed to remove role (status ${response.statusCode})'),
    );
  }

  @override
  Future<ApiResult<UserRoleModel>> updateUserRole(
    UserRoleModel userRole,
  ) async {
    final response = await dioClient.dio.put(
      '/user-roles/${userRole.syncUuid}',
      data: userRole.toMap(),
    );
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      Map<String, dynamic> payload = response.data as Map<String, dynamic>;
      if (payload['data'] is Map<String, dynamic>) {
        payload = payload['data'] as Map<String, dynamic>;
      }
      return ApiResult(
        data: safeParse(
          'UserRoleModel',
          payload,
          UserRoleModel.fromMap,
          requestId: requestId,
        ),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception(
        'Failed to update user role (status ${response.statusCode})',
      ),
    );
  }

  @override
  Future<ApiResult<RoleModel>> createRole(RoleModel role) async {
    final response = await dioClient.dio.post('/roles', data: role.toMap());

    if (response.statusCode == 200 || response.statusCode == 201) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      Map<String, dynamic> payload = response.data as Map<String, dynamic>;
      if (payload['data'] is Map<String, dynamic>) {
        payload = payload['data'] as Map<String, dynamic>;
      }
      return ApiResult(
        data: safeParse(
          'RoleModel',
          payload,
          RoleModel.fromMap,
          requestId: requestId,
        ),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception('Failed to create role (status ${response.statusCode})'),
    );
  }

  @override
  Future<ApiResult<void>> deleteRole(
    String roleUuid, {
    int? expectedRevision,
  }) async {
    final response = await dioClient.dio.delete(
      '/roles/$roleUuid',
      options: Options(
        extra: {
          if (expectedRevision != null)
            'authorizationRevision': expectedRevision,
        },
      ),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      return ApiResult(
        response: response,
        data: null,
        e: Exception('Failed to delete role (status ${response.statusCode})'),
      );
    }
    return ApiResult(response: response, data: null);
  }

  @override
  Future<ApiResult<RoleModel>> updateRole(RoleModel role) async {
    final response = await dioClient.dio.put(
      '/roles/${role.syncUuid}',
      data: role.toMap(),
    );
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      Map<String, dynamic> payload = response.data as Map<String, dynamic>;
      if (payload['data'] is Map<String, dynamic>) {
        payload = payload['data'] as Map<String, dynamic>;
      }
      return ApiResult(
        data: safeParse(
          'RoleModel',
          payload,
          RoleModel.fromMap,
          requestId: requestId,
        ),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: null,
      e: Exception('Failed to update role (status ${response.statusCode})'),
    );
  }

  @override
  Future<ApiResult<List<RoleModel>>> getRoles() async {
    final response = await dioClient.dio.get('/roles');
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      final data = response.data;
      final List<dynamic> list = data is List
          ? data
          : (data['data'] as List? ?? []);
      return ApiResult(
        data: list
            .map(
              (e) => safeParse(
                'RoleModel',
                e as Map<String, dynamic>,
                RoleModel.fromMap,
                requestId: requestId,
              ),
            )
            .toList(),
        response: response,
      );
    }
    return ApiResult(
      response: response,
      data: [],
      e: Exception('Failed to fetch roles (status ${response.statusCode})'),
    );
  }
}
