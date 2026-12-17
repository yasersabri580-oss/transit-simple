import 'package:dio/dio.dart';
import 'package:transit/core/network/dio_client.dart';

class AuthRecoveryRepository {
  AuthRecoveryRepository(this._client);
  final DioClient _client;

  Future<void> request(String email) async {
    await _client.dio.post(
      '/auth/password/forgot',
      data: {'email': email.trim()},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }

  Future<void> reset(String token, String password) async {
    await _client.dio.post(
      '/auth/password/reset',
      data: {'token': token, 'password': password, 'confirm': password},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }
}
