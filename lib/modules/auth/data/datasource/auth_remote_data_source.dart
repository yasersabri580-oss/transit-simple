import 'package:transit/core/network/api_envelope.dart';
// implement the AuthRepository interface here

import 'package:dio/dio.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/network/safe_parse.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/data/model/auth_register.dart';
import 'package:transit/modules/auth/data/device_session_metadata.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';

abstract class AuthRemoteDataSource {
  // register tenant
  Future<AuthResponseModel> registerTenant(AuthRegister authRegister);
  // login user (returns auth response with token and user info)
  Future<AuthResponseModel> loginUser(String username, String password);
  Future<AuthResponseModel> loginGoogle(String idToken) =>
      throw UnimplementedError('Google sign-in is not available');
  // get current authenticated user's company/tenant
  Future<TenantModel> getCompany();
  // update current authenticated user's company/tenant
  Future<TenantModel> updateCompany(TenantModel tenant);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<AuthResponseModel> loginGoogle(String idToken) async {
    try {
      final response = await dioClient.dio.post(
        '/auth/google/login',
        data: {
          'id_token': idToken,
          'device': await DeviceSessionMetadata.read(),
        },
        options: Options(extra: {'bootstrapAuth': true}),
      );
      final model = AuthResponseModel.fromMap(AuthValues.map(response.data));
      model.validate();
      return model;
    } on DioException catch (e) {
      throw AuthContractFailure(switch (e.response?.statusCode) {
        401 => 'google_unlinked',
        403 => 'server_forbidden',
        429 => 'rate_limit',
        503 => 'google_unavailable',
        _ => switch (e.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout => 'timeout',
          DioExceptionType.connectionError => 'offline',
          _ => 'transport',
        },
      });
    }
  }

  @override
  Future<AuthResponseModel> registerTenant(AuthRegister authRegister) async {
    final response = await dioClient.dio.post(
      '/company_register',
      data: authRegister.toMap(),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      final model = safeParse(
        'AuthResponseModel',
        AuthValues.map(response.data),
        AuthResponseModel.fromMap,
        requestId: requestId,
      );
      // model.authRegister = authRegister;
      return model;
    }
    throw Exception(
      'Failed to register tenant (status ${response.statusCode})',
    );
  }

  @override
  Future<AuthResponseModel> loginUser(String username, String password) async {
    try {
      final device = await DeviceSessionMetadata.read();
      final response = await dioClient.dio.post(
        '/login',
        data: {
          'email': username.trim(),
          'password': password,
          'device': device,
        },
        options: Options(extra: {'bootstrapAuth': true}),
      );
      final payload = response.data is Map
          ? (response.data as Map)['data']
          : null;
      if (payload is Map && payload['verification_required'] == true) {
        final token = payload['verification_token']?.toString() ?? '';
        if (token.length != 43) {
          throw const AuthContractFailure('verification_response');
        }
        throw EmailVerificationRequired(token);
      }
      final model = AuthResponseModel.fromMap(AuthValues.map(response.data));
      model.validate();
      return model;
    } on DioException catch (e) {
      throw AuthContractFailure(switch (e.response?.statusCode) {
        401 => 'unauthorized',
        403 => 'server_forbidden',
        422 => 'validation',
        429 => 'rate_limit',
        _ => switch (e.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout => 'timeout',
          DioExceptionType.connectionError => 'offline',
          _ => 'transport',
        },
      });
    }
  }

  @override
  Future<TenantModel> getCompany() async {
    final response = await dioClient.dio.get('/company');
    if (response.statusCode == 200) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      // API response likely has 'data' envelope
      final payload = ApiEnvelope.object(response.data, nested: 'tenant');
      final model = safeParse(
        'TenantModel',
        payload,
        TenantModel.fromMap,
        requestId: requestId,
      );
      // Ensure the server-assigned ID is always used
      if (model.id == 0) {
        throw StateError(
          'getCompany: parsed tenant has id=0. '
          'Check the API response format for /company.',
        );
      }
      return model;
    }
    throw Exception('Failed to fetch company (status ${response.statusCode})');
  }

  @override
  Future<TenantModel> updateCompany(TenantModel tenant) async {
    if (tenant.syncUuid == null || tenant.syncUuid!.isEmpty) {
      throw ArgumentError('Cannot update company without syncUuid');
    }

    final response = await dioClient.dio.put(
      '/company-update',
      data: {
        'sync_uuid': tenant.syncUuid,
        'tenant_name': tenant.tenantName,
        'owner_name': tenant.ownerName,
        'phone': tenant.phone,
        'email': tenant.email,
        'address': tenant.address,
        'lang': tenant.lang ?? 'fa',
        'direction': tenant.direction ?? 'rtl',
        'date_type': tenant.dateType ?? 'shamsi',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final requestId = response.requestOptions.extra['requestId'] as String?;
      final payload = ApiEnvelope.object(response.data, nested: 'tenant');
      if (AuthValues.integer(payload['id']) != tenant.id ||
          payload['sync_uuid'] != tenant.syncUuid) {
        throw const AuthContractFailure('profile_response');
      }
      return safeParse(
        'TenantModel',
        {...tenant.toMap(), ...payload},
        TenantModel.fromMap,
        requestId: requestId,
      );
    }
    throw Exception('Failed to update company (status ${response.statusCode})');
  }
}
