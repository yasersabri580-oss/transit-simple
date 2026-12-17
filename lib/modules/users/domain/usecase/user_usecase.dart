import 'package:transit/core/result/result.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/domain/repository/user_repository.dart';

class GetUsersUseCase {
  final UserRepository repository;
  GetUsersUseCase({required this.repository});
  Future<Result<List<UserModel>>> call({int? tenantId}) async {
    try {
      return Success(await repository.getUsers(tenantId: tenantId));
    } catch (e) {
      return Failure(e);
    }
  }
}

class WatchUsersUseCase {
  final UserRepository repository;
  WatchUsersUseCase({required this.repository});
  Stream<List<UserModel>> call({int? tenantId}) =>
      repository.watchUsers(tenantId: tenantId);
}

class CreateUserUseCase {
  final UserRepository repository;
  CreateUserUseCase({required this.repository});
  Future<Result<UserModel>> call({
    required String name,
    required String username,
    required String email,
    required String password,
    String? partyUuid,
    String role = 'admin',
    String status = 'active',
    required String syncUuid,
    String syncStatus = 'pending',
    required int tenantId,
  }) async {
    try {
      return Success(
        await repository.createUser(
          name: name,
          username: username,
          email: email,
          password: password,
          partyUuid: partyUuid,
          role: role,
          status: status,
          syncUuid: syncUuid,
          syncStatus: syncStatus,
          tenantId: tenantId,
        ),
      );
    } catch (e) {
      return Failure(e);
    }
  }
}

class UpdateUserUseCase {
  final UserRepository repository;
  UpdateUserUseCase({required this.repository});
  Future<Result<UserModel>> call({
    required String syncUuid,
    required String name,
    required String username,
    required String email,
    String? password,
    String? partyUuid,
    bool updatePartyLink = false,
    String role = 'admin',
    String status = 'active',
  }) async {
    try {
      return Success(
        await repository.updateUser(
          syncUuid: syncUuid,
          name: name,
          username: username,
          email: email,
          password: password,
          partyUuid: partyUuid,
          updatePartyLink: updatePartyLink,
          role: role,
          status: status,
        ),
      );
    } catch (e) {
      return Failure(e);
    }
  }
}

class DeleteUserUseCase {
  final UserRepository repository;
  DeleteUserUseCase({required this.repository});
  Future<Result<void>> call(String syncUuid) async {
    try {
      await repository.deleteUser(syncUuid);
      return const Success(null);
    } catch (e) {
      return Failure(e);
    }
  }
}
