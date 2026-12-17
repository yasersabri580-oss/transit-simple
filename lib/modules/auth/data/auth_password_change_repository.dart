import 'package:dio/dio.dart';
import 'package:transit/core/network/dio_client.dart';

class AuthPasswordChangeRepository {
  AuthPasswordChangeRepository(this._client);
  final DioClient _client;

  Future<void> sendCode(String currentPassword) async {
    await _client.dio.post(
      '/auth/password/change-code',
      data: {'current_password': currentPassword},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }

  Future<void> change(
    String currentPassword,
    String code,
    String password,
  ) async {
    await _client.dio.post(
      '/auth/password',
      data: {
        'current_password': currentPassword,
        'code': code,
        'password': password,
        'confirm': password,
      },
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }
}
