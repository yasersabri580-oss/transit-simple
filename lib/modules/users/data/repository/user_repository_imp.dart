import 'package:transit/core/sync/sync_manager.dart';
import 'package:transit/modules/users/data/datasource/user_local_data_source.dart';
import 'package:transit/modules/users/data/datasource/user_remote_data_source.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/domain/repository/user_repository.dart';

class UserRepositoryImp implements UserRepository {
  final UserLocalDataSource localDataSource;
  final UserRemoteDataSource remoteDataSource;
  final SyncManager syncManager;

  UserRepositoryImp({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.syncManager,
  });

  @override
  Future<List<UserModel>> getUsers({int? tenantId}) async {
    final local = await localDataSource.getUsers(tenantId: tenantId);
    return local;
  }

  @override
  Stream<List<UserModel>> watchUsers({int? tenantId}) =>
      localDataSource.watchUsers(tenantId: tenantId);
  @override
  Future<UserModel> createUser({
    required String name,
    required String username,
    required String email,
    required String password,
    String? partyUuid,
    String role = 'employee',
    String status = 'active',
    required String syncUuid,
    required int tenantId,
    String syncStatus = 'pending',
  }) => localDataSource.createUser(
    name: name,
    username: username,
    email: email,
    password: password,
    partyUuid: partyUuid,
    role: role,
    status: status,
    tenantId: tenantId, // Assuming tenantId is not used in this context
    syncStatus: 'pending',
    syncUuid: syncUuid,
  );
  @override
  Future<UserModel> updateUser({
    required String syncUuid,
    required String name,
    required String username,
    required String email,
    String? password,
    String? partyUuid,
    bool updatePartyLink = false,
    String role = 'employee',
    String status = 'active',
  }) => localDataSource.updateUser(
    syncUuid: syncUuid,
    name: name,
    username: username,

    email: email,
    password: password,
    partyUuid: partyUuid,
    updatePartyLink: updatePartyLink,
    role: role,
    status: status,
  );
  @override
  Future<void> deleteUser(String syncUuid) =>
      localDataSource.deleteUser(syncUuid);
  @override
  Future<void> upsertFromRemote(UserModel model) =>
      localDataSource.upsertFromRemote(model);
}
