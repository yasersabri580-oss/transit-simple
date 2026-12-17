import 'package:dio/dio.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/modules/auth/data/datasource/auth_local_data_source.dart';
import 'package:transit/modules/auth/data/device_session_metadata.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';

class AuthEmailVerificationRepository {
  AuthEmailVerificationRepository(this._client);
  final DioClient _client;

  Future<String> resend(String token) async {
    final response = await _client.dio.post(
      '/auth/email/resend',
      data: {'verification_token': token},
      options: Options(extra: {'bootstrapAuth': true}),
    );
    final data = (response.data as Map)['data'] as Map;
    final next = data['verification_token']?.toString() ?? '';
    if (next.length != 43) {
      throw const AuthContractFailure('verification_response');
    }
    return next;
  }

  Future<void> verify(String token, String code) async {
    final device = await DeviceSessionMetadata.read();
    final response = await _client.dio.post(
      '/auth/email/verify',
      data: {'verification_token': token, 'code': code, 'device': device},
      options: Options(extra: {'bootstrapAuth': true}),
    );
    final model = AuthResponseModel.fromMap(AuthValues.map(response.data));
    model.validate();
    await sl<AuthLocalDataSource>().saveAuth(model);
    await sl<TenantManager>().initialize();
    if (!sl<TenantManager>().hasValidSession) {
      throw const AuthContractFailure('database');
    }
  }
}
