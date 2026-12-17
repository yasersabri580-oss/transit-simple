import 'package:transit/core/permissions/authorization_refresh_service.dart';
import 'package:get_it/get_it.dart';

import 'package:transit/modules/users/accessibility/data/datasource/accessbility_local_datasource.dart';
import 'package:transit/modules/users/accessibility/data/datasource/accessibility_remote_datasource.dart';
import 'package:transit/modules/users/accessibility/data/repository/accessiblity_repository_impl.dart';
import 'package:transit/modules/users/accessibility/domain/repository/accessbility_repository.dart';
import 'package:transit/modules/users/accessibility/domain/usecases/accessiblity_usecase.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';

class AccessiblityInjector {
  static void init(GetIt sl) {
    // Data Sources
    sl.registerFactory<AccessiblityRemoteDataSource>(
      () => AccessiblityRemoteDataSourceImpl(sl()),
    );

    sl.registerLazySingleton<AccessiblityLocalDataSource>(
      () => AccessiblityLocalDataSourceImpl(
        db: sl(),
        syncManager: sl(),
        remoteDataSource: sl<AccessiblityRemoteDataSource>(),
      ),
    );

    // Repository
    sl.registerFactory<AccessiblityRepository>(
      () => AccessiblityRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
        onAuthorizationChanged: () =>
            sl<AuthorizationRefreshService>().refreshAfterMutation(),
      ),
    );

    // Use Cases - Permissions
    sl.registerFactory(() => GetPermissionsUseCase(sl()));
    sl.registerFactory(() => WatchPermissionsUseCase(sl()));

    // Use Cases - Roles
    sl.registerFactory(() => GetRolesUseCase(sl()));
    sl.registerFactory(() => WatchRolesUseCase(sl()));
    sl.registerFactory(() => CreateRoleUseCase(sl()));
    sl.registerFactory(() => UpdateRoleUseCase(sl()));
    sl.registerFactory(() => DeleteRoleUseCase(sl()));

    // Use Cases - Role Permissions
    sl.registerFactory(() => GetRolesPermissionsUseCase(sl()));
    sl.registerFactory(() => WatchRolePermissionsUseCase(sl()));
    sl.registerFactory(() => AssignPermissionOrRemoveToRoleUseCase(sl()));
    sl.registerFactory(() => UpdatePermissionFromRoleUseCase(sl()));
    sl.registerFactory(() => RemovePermissionFromRoleUseCase(sl()));

    // Use Cases - User Roles
    sl.registerFactory(() => GetUserRolesUseCase(sl()));
    sl.registerFactory(() => GetAllUserRolesUseCase(sl()));
    sl.registerFactory(() => WatchUserRolesUseCase(sl()));
    sl.registerFactory(() => AssignRoleToUserUseCase(sl()));
    sl.registerFactory(() => UpdateUserRoleUseCase(sl()));
    sl.registerFactory(() => RemoveRoleFromUserUseCase(sl()));

    // Bloc
    sl.registerFactory(
      () => AccessibilityBloc(
        // Permissions
        getPermissionsUseCase: sl(),
        watchPermissionsUseCase: sl(),
        // Roles
        getRolesUseCase: sl(),
        createRoleUseCase: sl(),
        updateRoleUseCase: sl(),
        deleteRoleUseCase: sl(),
        watchRolesUseCase: sl(),
        // Role Permissions
        getRolesPermissionsUseCase: sl(),
        assignPermissionOrRemoveToRoleUseCase: sl(),
        updatePermissionFromRoleUseCase: sl(),
        removePermissionFromRoleUseCase: sl(),
        watchRolePermissionsUseCase: sl(),
        // User Roles
        getUserRolesUseCase: sl(),
        getAllUserRolesUseCase: sl(),
        assignRoleToUserUseCase: sl(),
        updateUserRoleUseCase: sl(),
        removeRoleFromUserUseCase: sl(),
        watchUserRolesUseCase: sl(),
      ),
    );
  }
}
