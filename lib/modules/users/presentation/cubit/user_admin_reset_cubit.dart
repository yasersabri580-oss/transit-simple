import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/users/data/user_admin_reset_repository.dart';

enum UserAdminResetStatus { idle, sending, sent, failed }

class UserAdminResetState {
  const UserAdminResetState(this.status, {this.errorCode});
  final UserAdminResetStatus status;
  final int? errorCode;
}

class UserAdminResetCubit extends Cubit<UserAdminResetState> {
  UserAdminResetCubit(this._repository)
    : super(const UserAdminResetState(UserAdminResetStatus.idle));
  final UserAdminResetRepository _repository;

  Future<void> send(String userUuid) async {
    if (state.status == UserAdminResetStatus.sending) return;
    emit(const UserAdminResetState(UserAdminResetStatus.sending));
    try {
      await _repository.send(userUuid);
      if (!isClosed) emit(const UserAdminResetState(UserAdminResetStatus.sent));
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          UserAdminResetState(
            UserAdminResetStatus.failed,
            errorCode: error.response?.statusCode,
          ),
        );
      }
    } catch (_) {
      if (!isClosed)
        emit(const UserAdminResetState(UserAdminResetStatus.failed));
    }
  }
}
