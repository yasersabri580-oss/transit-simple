import 'package:transit/core/network/dio_client.dart';

class UserAdminResetRepository {
  UserAdminResetRepository(this._client);
  final DioClient _client;

  Future<void> send(String userUuid) async {
    await _client.dio.post('/users/$userUuid/password-reset');
  }
}
