import 'package:transit/core/network/dio_client.dart';

class GoogleLinkRepository {
  GoogleLinkRepository(this.client);
  final DioClient client;

  Future<bool> status() async {
    final response = await client.dio.get('/auth/google/status');
    final data = (response.data as Map)['data'] as Map;
    return data['linked'] == true;
  }

  Future<void> link(String idToken, String password) async {
    await client.dio.post(
      '/auth/google/link',
      data: {'id_token': idToken, 'current_password': password},
    );
  }

  Future<void> unlink(String password) async {
    await client.dio.post(
      '/auth/google/unlink',
      data: {'current_password': password},
    );
  }
}
