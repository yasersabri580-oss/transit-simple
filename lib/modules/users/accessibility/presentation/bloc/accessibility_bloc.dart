import 'package:transit/core/router/app_router.dart';
import 'package:transit/core/toast/toast_localizations.dart';
import 'package:transit/modules/users/accessibility/presentation/access_error_message.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/core/result/result.dart';
import 'package:transit/core/toast/toast_enums.dart';
import 'package:transit/modules/users/accessibility/domain/usecases/accessiblity_usecase.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_state.dart';
import 'package:toast_kit/toast_kit.dart';

class AccessibilityBloc extends Bloc<AccessibilityEvent, AccessibilityState> {
  // Permissions
  final GetPermissionsUseCase getPermissionsUseCase;
  final WatchPermissionsUseCase? watchPermissionsUseCase;

  // Roles
  final GetRolesUseCase getRolesUseCase;
  final CreateRoleUseCase createRoleUseCase;
  final UpdateRoleUseCase updateRoleUseCase;
  final DeleteRoleUseCase deleteRoleUseCase;
  final WatchRolesUseCase? watchRolesUseCase;

  // Role Permissions
  final GetRolesPermissionsUseCase getRolesPermissionsUseCase;
  final AssignPermissionOrRemoveToRoleUseCase
  assignPermissionOrRemoveToRoleUseCase;
  final UpdatePermissionFromRoleUseCase updatePermissionFromRoleUseCase;
  final RemovePermissionFromRoleUseCase removePermissionFromRoleUseCase;
  final WatchRolePermissionsUseCase? watchRolePermissionsUseCase;

  // User Roles
  final GetUserRolesUseCase getUserRolesUseCase;
  final GetAllUserRolesUseCase getAllUserRolesUseCase;
  final AssignRoleToUserUseCase assignRoleToUserUseCase;
  final UpdateUserRoleUseCase updateUserRoleUseCase;
  final RemoveRoleFromUserUseCase removeRoleFromUserUseCase;
  final WatchUserRolesUseCase? watchUserRolesUseCase;

  AccessibilityBloc({
    required this.getPermissionsUseCase,
    this.watchPermissionsUseCase,
    required this.getRolesUseCase,
    required this.createRoleUseCase,
    required this.updateRoleUseCase,
    required this.deleteRoleUseCase,
    this.watchRolesUseCase,
    required this.getRolesPermissionsUseCase,
    required this.assignPermissionOrRemoveToRoleUseCase,
    required this.updatePermissionFromRoleUseCase,
    required this.removePermissionFromRoleUseCase,
    this.watchRolePermissionsUseCase,
    required this.getUserRolesUseCase,
    required this.getAllUserRolesUseCase,
    required this.assignRoleToUserUseCase,
    required this.updateUserRoleUseCase,
    required this.removeRoleFromUserUseCase,
    this.watchUserRolesUseCase,
  }) : super(const AccessibilityState()) {
    // Permissions
    on<LoadPermissionsEvent>(_onLoadPermissions, transformer: concurrent());
    if (watchPermissionsUseCase != null) {
      on<WatchPermissionsEvent>(
        _onWatchPermissions,
        transformer: restartable(),
      );
    }

    // Roles
    on<LoadRolesEvent>(_onLoadRoles, transformer: concurrent());
    on<CreateRoleEvent>(_onCreateRole);
    on<UpdateRoleEvent>(_onUpdateRole);
    on<DeleteRoleEvent>(_onDeleteRole);
    if (watchRolesUseCase != null) {
      on<WatchRolesEvent>(_onWatchRoles, transformer: restartable());
    }

    // Role Permissions
    on<LoadRolesPermissionsEvent>(
      _onLoadRolesPermissions,
      transformer: concurrent(),
    );
    on<AssignOrRemovePermissionToRoleEvent>(_onAssignOrRemovePermissionToRole);
    on<UpdatePermissionFromRoleEvent>(_onUpdatePermissionFromRole);
    on<RemovePermissionFromRoleEvent>(_onRemovePermissionFromRole);
    if (watchRolePermissionsUseCase != null) {
      on<WatchRolePermissionsEvent>(
        _onWatchRolePermissions,
        transformer: restartable(),
      );
    }

    // User Roles
    on<GetUserRolesEvent>(_onGetUserRoles, transformer: concurrent());
    on<GetAllUserRolesEvent>(_onGetAllUserRoles);
    on<AssignRoleToUserEvent>(_onAssignRoleToUser);
    on<UpdateUserRoleEvent>(_onUpdateUserRole);
    on<RemoveRoleFromUserEvent>(_onRemoveRoleFromUser);
    if (watchUserRolesUseCase != null) {
      on<WatchUserRolesEvent>(_onWatchUserRoles, transformer: restartable());
    }
  }

  void _showErrorToast(Object exception) {
    ToastKit.channel(AppToastChannel.accessibility.name).error(
      accessErrorMessage(
        exception,
        ToastLocalizations.of(navigatorKey.currentContext).localeName,
      ),
      customVariantName: AppToastVariant.accessibilityError.name,
    );
  }

  // ── Permissions ───────────────────────────────────────────────────────

  Future<void> _onLoadPermissions(
    LoadPermissionsEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await getPermissionsUseCase();
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            permissions: data,
            permissionsLoaded: true,
          ),
        );
      case Failure(:final exception):
        AppLogger.error('Failed to load permissions', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onWatchPermissions(
    WatchPermissionsEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await emit.forEach(
      watchPermissionsUseCase!.call(tenantId: event.tenantId),
      onData: (permissions) => state.copyWith(
        isLoading: false,
        permissions: permissions,
        permissionsLoaded: true,
      ),
      onError: (e, _) {
        AppLogger.error('Failed to watch permissions', error: e);
        _showErrorToast(e);
        return state.copyWith(isLoading: false);
      },
    );
  }

  // ── Roles ─────────────────────────────────────────────────────────────

  Future<void> _onLoadRoles(
    LoadRolesEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await getRolesUseCase();
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(isLoading: false, roles: data, rolesLoaded: true));
      case Failure(:final exception):
        AppLogger.error('Failed to load roles', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onCreateRole(
    CreateRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await createRoleUseCase(event.role);
    event.completion?.complete(result is Success);
    emit(state.copyWith(isLoading: false));
    switch (result) {
      case Success():
        break;
      case Failure(:final exception):
        AppLogger.error('Failed to create role', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onUpdateRole(
    UpdateRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await updateRoleUseCase(event.role);
    event.completion?.complete(result is Success);
    emit(state.copyWith(isLoading: false));
    switch (result) {
      case Success():
        break;
      case Failure(:final exception):
        AppLogger.error('Failed to update role', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onDeleteRole(
    DeleteRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await deleteRoleUseCase(
      event.roleUuid,
      expectedRevision: event.expectedRevision,
    );
    event.completion?.complete(result is Success);
    emit(state.copyWith(isLoading: false));
    switch (result) {
      case Failure(:final exception):
        AppLogger.error('Failed to delete role', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
      case Success<void>():
        break;
    }
  }

  Future<void> _onWatchRoles(
    WatchRolesEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await emit.forEach(
      watchRolesUseCase!.call(tenantId: event.tenantId),
      onData: (roles) =>
          state.copyWith(isLoading: false, roles: roles, rolesLoaded: true),
      onError: (e, _) {
        AppLogger.error('Failed to watch roles', error: e);
        _showErrorToast(e);
        return state.copyWith(isLoading: false);
      },
    );
  }

  // ── Role Permissions ─────────────────────────────────────────────────

  Future<void> _onLoadRolesPermissions(
    LoadRolesPermissionsEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await getRolesPermissionsUseCase();
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            rolePermissions: data,
            rolePermissionsLoaded: true,
          ),
        );
      case Failure(:final exception):
        AppLogger.error('Failed to load role permissions', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onAssignOrRemovePermissionToRole(
    AssignOrRemovePermissionToRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await assignPermissionOrRemoveToRoleUseCase(
      event.rolePermissions,
      event.rolePermissionsUuid,
      expectedRevision: event.expectedRevision,
    );
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(isLoading: false, permissionCommitRevision: data));
        break;
      case Failure(:final exception):
        AppLogger.error(
          'Failed to assign permission to role',
          error: exception,
        );
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
    event.completion?.complete(result is Success);
  }

  Future<void> _onUpdatePermissionFromRole(
    UpdatePermissionFromRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await updatePermissionFromRoleUseCase(event.rolePermission);
    switch (result) {
      case Success():
        break;
      case Failure(:final exception):
        AppLogger.error('Failed to update role permission', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onRemovePermissionFromRole(
    RemovePermissionFromRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await removePermissionFromRoleUseCase(
      event.rolePermissionUuid,
    );
    switch (result) {
      case Success():
        await _refreshRolePermissions(emit);
      case Failure(:final exception):
        AppLogger.error(
          'Failed to remove permission from role',
          error: exception,
        );
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _refreshRolePermissions(Emitter<AccessibilityState> emit) async {
    final loadResult = await getRolesPermissionsUseCase();
    switch (loadResult) {
      case Success(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            rolePermissions: data,
            rolePermissionsLoaded: true,
          ),
        );
      case Failure(:final exception):
        AppLogger.error('Failed to refresh role permissions', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onWatchRolePermissions(
    WatchRolePermissionsEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await emit.forEach(
      watchRolePermissionsUseCase!.call(tenantId: event.tenantId),
      onData: (rolePermissions) => state.copyWith(
        isLoading: false,
        rolePermissions: rolePermissions,
        rolePermissionsLoaded: true,
      ),
      onError: (e, _) {
        AppLogger.error('Failed to watch role permissions', error: e);
        _showErrorToast(e);
        return state.copyWith(isLoading: false);
      },
    );
  }

  // ── User Roles ───────────────────────────────────────────────────────

  Future<void> _onGetUserRoles(
    GetUserRolesEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await getUserRolesUseCase(event.userSyncUuid);
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            userRoles: data,
            userRolesLoaded: true,
          ),
        );
      case Failure(:final exception):
        AppLogger.error('Failed to load user roles', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onGetAllUserRoles(
    GetAllUserRolesEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await getAllUserRolesUseCase();
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            userRoles: data,
            userRolesLoaded: true,
          ),
        );
      case Failure(:final exception):
        AppLogger.error('Failed to load all user roles', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onAssignRoleToUser(
    AssignRoleToUserEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await assignRoleToUserUseCase(event.userRole);
    switch (result) {
      case Success():
        await _refreshUserRoles(emit);
      case Failure(:final exception):
        AppLogger.error('Failed to assign role to user', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onUpdateUserRole(
    UpdateUserRoleEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await updateUserRoleUseCase(event.userRole);
    switch (result) {
      case Success():
        await _refreshUserRoles(emit);
      case Failure(:final exception):
        AppLogger.error('Failed to update user role', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onRemoveRoleFromUser(
    RemoveRoleFromUserEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await removeRoleFromUserUseCase(event.userRole);
    switch (result) {
      case Success():
        await _refreshUserRoles(emit);
      case Failure(:final exception):
        AppLogger.error('Failed to remove role from user', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _refreshUserRoles(Emitter<AccessibilityState> emit) async {
    final loadResult = await getAllUserRolesUseCase();
    switch (loadResult) {
      case Success(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            userRoles: data,
            userRolesLoaded: true,
          ),
        );
      case Failure(:final exception):
        AppLogger.error('Failed to refresh user roles', error: exception);
        _showErrorToast(exception);
        emit(state.copyWith(isLoading: false));
      case Cancelled():
        emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onWatchUserRoles(
    WatchUserRolesEvent event,
    Emitter<AccessibilityState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await emit.forEach(
      watchUserRolesUseCase!.call(tenantId: event.tenantId),
      onData: (userRoles) => state.copyWith(
        isLoading: false,
        userRoles: userRoles,
        userRolesLoaded: true,
      ),
      onError: (e, _) {
        AppLogger.error('Failed to watch user roles', error: e);
        _showErrorToast(e);
        return state.copyWith(isLoading: false);
      },
    );
  }
}
