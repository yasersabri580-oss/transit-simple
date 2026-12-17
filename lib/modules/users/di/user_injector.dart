import 'package:transit/core/permissions/authorization_refresh_service.dart';
import 'package:transit/core/sync/initial_sync_scheduler.dart';
import 'package:get_it/get_it.dart';
import 'package:transit/modules/users/data/datasource/user_local_data_source.dart';
import 'package:transit/modules/users/data/datasource/user_remote_data_source.dart';
import 'package:transit/modules/users/data/repository/user_repository_imp.dart';
import 'package:transit/modules/users/domain/repository/user_repository.dart';
import 'package:transit/modules/users/domain/usecase/user_usecase.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';

class UserInjector {
  static void init(GetIt sl) {
    sl.registerFactory<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(dioClient: sl()),
    );
    // Users (local-only)
    sl.registerLazySingleton<UserLocalDataSource>(
      () => UserLocalDataSourceImpl(
        db: sl(),
        syncManager: sl(),
        remoteDataSource: sl<UserRemoteDataSource>(),
        accessiblityLocalDataSource: sl(),
        refreshAuthorization: () =>
            sl<AuthorizationRefreshService>().refreshAfterMutation(),
      ),
    );
    sl.registerFactory<UserRepository>(
      () => UserRepositoryImp(
        localDataSource: sl(),
        remoteDataSource: sl(),
        syncManager: sl(),
      ),
    );
    sl.registerFactory(() => GetUsersUseCase(repository: sl()));
    sl.registerFactory(() => CreateUserUseCase(repository: sl()));
    sl.registerFactory(() => UpdateUserUseCase(repository: sl()));
    sl.registerFactory(() => DeleteUserUseCase(repository: sl()));
    sl.registerFactory(() => WatchUsersUseCase(repository: sl()));
    sl.registerFactory(
      () => UserBloc(
        refreshUserAccess: () =>
            sl<InitialSyncScheduler>().refresh({'userRole'}),
        refreshUsers: () => sl<InitialSyncScheduler>().refresh({'users'}),
        getUsersUseCase: sl(),
        createUserUseCase: sl(),
        updateUserUseCase: sl(),
        deleteUserUseCase: sl(),
        watchUsersUseCase: sl(),
      ),
    );
  }
}
