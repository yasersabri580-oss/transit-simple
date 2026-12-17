import 'package:equatable/equatable.dart';
import 'package:transit/modules/users/data/model/user_model.dart';

enum UserLoadStatus { initial, loading, success, failure }

enum UserMutationStatus { idle, loading, success, failure }

enum UserMutationType { none, create, update, delete }

class UserState extends Equatable {
  static const _unset = Object();

  final List<UserModel> users;

  final UserLoadStatus loadStatus;

  final UserMutationStatus mutationStatus;
  final UserMutationType mutationType;
  final String? mutatingUserUuid;

  final String? error;
  final String? successMessage;

  const UserState({
    this.users = const [],
    this.loadStatus = UserLoadStatus.initial,
    this.mutationStatus = UserMutationStatus.idle,
    this.mutationType = UserMutationType.none,
    this.mutatingUserUuid,
    this.error,
    this.successMessage,
  });

  UserState copyWith({
    List<UserModel>? users,
    UserLoadStatus? loadStatus,
    UserMutationStatus? mutationStatus,
    UserMutationType? mutationType,
    Object? mutatingUserUuid = _unset,
    Object? error = _unset,
    Object? successMessage = _unset,
  }) {
    return UserState(
      users: users ?? this.users,
      loadStatus: loadStatus ?? this.loadStatus,
      mutationStatus: mutationStatus ?? this.mutationStatus,
      mutationType: mutationType ?? this.mutationType,

      mutatingUserUuid: identical(mutatingUserUuid, _unset)
          ? this.mutatingUserUuid
          : mutatingUserUuid as String?,

      error: identical(error, _unset) ? this.error : error as String?,

      successMessage: identical(successMessage, _unset)
          ? this.successMessage
          : successMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    users,
    loadStatus,
    mutationStatus,
    mutationType,
    mutatingUserUuid,
    error,
    successMessage,
  ];

  // get the user by uuid
  UserModel? getUserByUuid(String? uuid) {
    if (uuid == null) return null;

    return users.where((u) => u.syncUuid == uuid).firstOrNull;
  }
}
