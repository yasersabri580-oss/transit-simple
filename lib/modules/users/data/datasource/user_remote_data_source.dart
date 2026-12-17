import 'package:transit/core/network/api_envelope.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/network/safe_parse.dart';
import 'package:transit/core/result/result.dart';
import 'package:transit/modules/users/data/model/user_model.dart';

abstract class UserRemoteDataSource {
  Future<ApiResult<List<UserModel>>> getUsers();
  Future<ApiResult<UserModel>> createUser(
    Map<String, dynamic> data,
    String syncUuid,
  );
  Future<ApiResult<UserModel>> updateUser(
    String syncUuid,
    Map<String, dynamic> data,
  );
  Future<ApiResult<void>> deleteUser(String syncUuid);

  Future<ApiResult<void>> getUser(String syncUuid);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  // SyncQueue ownership markers are local metadata, not API fields.
  Map<String, dynamic> _apiPayload(Map<String, dynamic> data) =>
      Map.fromEntries(data.entries.where((e) => !e.key.startsWith('_')));

  final DioClient dioClient;
  UserRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<ApiResult<void>> getUser(String syncUuid) async {
    final response = await dioClient.dio.get('/users/$syncUuid');
    return ApiResult(response: response, data: null);
  }

  @override
  Future<ApiResult<List<UserModel>>> getUsers() async {
    final r = await dioClient.dio.get('/users');
    if (r.statusCode == 200) {
      final rid = r.requestOptions.extra['requestId'] as String?;
      final data = r.data;
      final List<dynamic> list = data is List
          ? data
          : (data['data'] as List? ?? []);
      return ApiResult(
        response: r,
        data: list
            .map(
              (e) => safeParse(
                'UserModel',
                e as Map<String, dynamic>,
                UserModel.fromMap,
                requestId: rid,
              ),
            )
            .toList(),
      );
    }
    return ApiResult(
      response: r,
      data: [],
      e: Exception('Failed to fetch users (status ${r.statusCode})'),
    );
  }

  @override
  Future<ApiResult<UserModel>> createUser(
    Map<String, dynamic> data,
    String syncUuid,
  ) async {
    final r = await dioClient.dio.post(
      '/users',
      data: {..._apiPayload(data), 'sync_uuid': syncUuid},
    );
    if (r.statusCode == 200 || r.statusCode == 201) {
      final rid = r.requestOptions.extra['requestId'] as String?;
      return ApiResult(
        data: safeParse(
          'UserModel',
          ApiEnvelope.object(r.data),
          UserModel.fromMap,
          requestId: rid,
        ),
        response: r,
      );
    }
    return ApiResult(
      response: r,
      data: null,
      e: Exception('Failed to create user (status ${r.statusCode})'),
    );
  }

  @override
  Future<ApiResult<UserModel>> updateUser(
    String syncUuid,
    Map<String, dynamic> data,
  ) async {
    final r = await dioClient.dio.put(
      '/users/$syncUuid',
      data: _apiPayload(data),
    );
    if (r.statusCode == 200) {
      final rid = r.requestOptions.extra['requestId'] as String?;
      final p = ApiEnvelope.object(r.data);

      return ApiResult(
        data: safeParse('UserModel', p, UserModel.fromMap, requestId: rid),
        response: r,
      );
    }
    return ApiResult(
      response: r,
      data: null,
      e: Exception('Failed to update user (status ${r.statusCode})'),
    );
  }

  @override
  Future<ApiResult<void>> deleteUser(String syncUuid) async {
    final r = await dioClient.dio.delete('/users/$syncUuid');
    if (r.statusCode != 200 && r.statusCode != 204) {
      return ApiResult(
        response: r,
        data: null,
        e: Exception('Failed to delete user (status ${r.statusCode})'),
      );
    }
    return ApiResult(response: r, data: null);
  }
}
