import 'package:transit/core/router/app_router.dart';
import 'package:transit/core/toast/toast_localizations.dart';
import 'package:transit/modules/users/accessibility/presentation/access_error_message.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/core/result/result.dart';
import 'package:transit/core/toast/toast_enums.dart';
import 'package:transit/modules/users/data/model/user_model.dart';

import 'package:transit/modules/users/domain/usecase/user_usecase.dart';
import 'package:transit/modules/users/presentation/bloc/user_event.dart';
import 'package:transit/modules/users/presentation/bloc/user_state.dart';

import 'package:toast_kit/toast_kit.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsersUseCase getUsersUseCase;
  final Future<void> Function()? refreshUsers;
  final Future<void> Function()? refreshUserAccess;
  final CreateUserUseCase createUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final DeleteUserUseCase deleteUserUseCase;
  final WatchUsersUseCase watchUsersUseCase;

  UserBloc({
    this.refreshUsers,
    this.refreshUserAccess,
    required this.getUsersUseCase,
    required this.createUserUseCase,
    required this.updateUserUseCase,
    required this.deleteUserUseCase,
    required this.watchUsersUseCase,
  }) : super(const UserState()) {
    on<LoadUsersEvent>(_onLoad, transformer: restartable());

    on<WatchUsersEvent>(_onWatch, transformer: restartable());

    on<CreateUserEvent>(_onCreate);

    on<UpdateUserEvent>(_onUpdate);

    on<DeleteUserEvent>(_onDelete);
  }

  String _message(Object error) => accessErrorMessage(
    error,
    ToastLocalizations.of(navigatorKey.currentContext).localeName,
  );

  void _showErrorToast(Object exception) {
    ToastKit.channel(AppToastChannel.users.name).error(
      _message(exception),
      customVariantName: AppToastVariant.usersError.name,
    );
  }

  // ---------------------------------------------------------------------------
  // LOAD
  // ---------------------------------------------------------------------------

  Future<void> _onLoad(LoadUsersEvent event, Emitter<UserState> emit) async {
    emit(state.copyWith(loadStatus: UserLoadStatus.loading, error: null));

    if (event.refreshFromServer) {
      try {
        await refreshUsers?.call();
      } catch (error) {
        emit(
          state.copyWith(
            loadStatus: UserLoadStatus.failure,
            error: _message(error),
          ),
        );
        return;
      }
      if (emit.isDone) return;
    }
    final result = await getUsersUseCase(tenantId: event.tenantId);

    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            users: data,
            loadStatus: UserLoadStatus.success,
            error: null,
          ),
        );

      case Failure(:final exception):
        AppLogger.error('Failed to load users', error: exception);

        _showErrorToast(exception);

        emit(
          state.copyWith(
            loadStatus: UserLoadStatus.failure,
            error: _message(exception),
          ),
        );

      case Cancelled():
        emit(
          state.copyWith(
            loadStatus: state.users.isEmpty
                ? UserLoadStatus.initial
                : UserLoadStatus.success,
          ),
        );
    }
  }

  // ---------------------------------------------------------------------------
  // WATCH
  // ---------------------------------------------------------------------------

  Future<void> _onWatch(WatchUsersEvent event, Emitter<UserState> emit) async {
    await emit.forEach<List<UserModel>>(
      watchUsersUseCase(tenantId: event.tenantId),
      onData: (users) {
        return state.copyWith(
          users: users,
          loadStatus: UserLoadStatus.success,
          error: null,
        );
      },
      onError: (error, stackTrace) {
        AppLogger.error(
          'Failed to watch users',
          error: error,
          stackTrace: stackTrace,
        );

        _showErrorToast(error);

        return state.copyWith(
          loadStatus: UserLoadStatus.failure,
          error: _message(error),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------

  Future<void> _onCreate(CreateUserEvent event, Emitter<UserState> emit) async {
    emit(
      state.copyWith(
        mutationStatus: UserMutationStatus.loading,
        mutationType: UserMutationType.create,
        mutatingUserUuid: event.syncUuid,
        error: null,
        successMessage: null,
      ),
    );

    final result = await createUserUseCase(
      name: event.name,
      username: event.username,
      email: event.email,
      password: event.password,
      partyUuid: event.partyUuid,
      role: event.role,
      status: event.status,
      tenantId: event.tenantId,
      syncUuid: event.syncUuid,
      syncStatus: event.syncStatus,
    );

    switch (result) {
      case Success():
        // Refresh the acknowledged user's default role links through the same DAG.
        if (refreshUserAccess != null) {
          try {
            await refreshUserAccess!();
          } catch (_) {
            /* creation is already acknowledged */
          }
        }
        emit(
          state.copyWith(
            mutationStatus: UserMutationStatus.success,
            mutationType: UserMutationType.create,
            mutatingUserUuid: null,
            error: null,
            successMessage: 'addedSuccessfully',
          ),
        );

      case Failure(:final exception):
        AppLogger.error('Failed to create user', error: exception);

        _showErrorToast(exception);

        emit(
          state.copyWith(
            mutationStatus: UserMutationStatus.failure,
            mutationType: UserMutationType.create,
            mutatingUserUuid: null,
            error: _message(exception),
            successMessage: null,
          ),
        );

      case Cancelled():
        _resetMutation(emit);
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------

  Future<void> _onUpdate(UpdateUserEvent event, Emitter<UserState> emit) async {
    emit(
      state.copyWith(
        mutationStatus: UserMutationStatus.loading,
        mutationType: UserMutationType.update,
        mutatingUserUuid: event.syncUuid,
        error: null,
        successMessage: null,
      ),
    );

    final result = await updateUserUseCase(
      syncUuid: event.syncUuid,
      name: event.name,
      username: event.username,
      email: event.email,
      password: event.password,
      partyUuid: event.partyUuid,
      updatePartyLink: event.updatePartyLink,
      role: event.role,
      status: event.status,
    );

    switch (result) {
      case Success():
        emit(
          state.copyWith(
            mutationStatus: UserMutationStatus.success,
            mutationType: UserMutationType.update,
            mutatingUserUuid: null,
            error: null,
            successMessage: 'updatedSuccessfully',
          ),
        );

      case Failure(:final exception):
        AppLogger.error('Failed to update user', error: exception);

        _showErrorToast(exception);

        emit(
          state.copyWith(
            mutationStatus: UserMutationStatus.failure,
            mutationType: UserMutationType.update,
            mutatingUserUuid: null,
            error: _message(exception),
            successMessage: null,
          ),
        );

      case Cancelled():
        _resetMutation(emit);
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  Future<void> _onDelete(DeleteUserEvent event, Emitter<UserState> emit) async {
    emit(
      state.copyWith(
        mutationStatus: UserMutationStatus.loading,
        mutationType: UserMutationType.delete,
        mutatingUserUuid: event.syncUuid,
        error: null,
        successMessage: null,
      ),
    );

    final result = await deleteUserUseCase(event.syncUuid);

    switch (result) {
      case Success():
        emit(
          state.copyWith(
            mutationStatus: UserMutationStatus.success,
            mutationType: UserMutationType.delete,
            mutatingUserUuid: null,
            error: null,
            successMessage: 'deletedSuccessfully',
          ),
        );

      case Failure(:final exception):
        AppLogger.error('Failed to delete user', error: exception);

        _showErrorToast(exception);

        emit(
          state.copyWith(
            mutationStatus: UserMutationStatus.failure,
            mutationType: UserMutationType.delete,
            mutatingUserUuid: null,
            error: _message(exception),
            successMessage: null,
          ),
        );

      case Cancelled():
        _resetMutation(emit);
    }
  }

  void _resetMutation(Emitter<UserState> emit) {
    emit(
      state.copyWith(
        mutationStatus: UserMutationStatus.idle,
        mutationType: UserMutationType.none,
        mutatingUserUuid: null,
        error: null,
        successMessage: null,
      ),
    );
  }
}
