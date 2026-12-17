import 'package:transit/modules/users/data/model/user_model.dart';

abstract class UserRepository {
  Future<List<UserModel>> getUsers({int? tenantId});
  Stream<List<UserModel>> watchUsers({int? tenantId});
  Future<UserModel> createUser({
    required String name,
    required String username,
    required String email,
    required String password,
    String? partyUuid,
    String role,
    String status,
    required String syncUuid,
    String syncStatus,
    required int tenantId,
  });
  Future<UserModel> updateUser({
    required String syncUuid,
    required String name,
    required String username,
    required String email,
    String? password,
    String? partyUuid,
    bool updatePartyLink = false,
    String role,
    String status,
  });
  Future<void> deleteUser(String syncUuid);
  Future<void> upsertFromRemote(UserModel model);
}
