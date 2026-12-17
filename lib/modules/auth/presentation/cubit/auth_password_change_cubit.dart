import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/auth/data/auth_password_change_repository.dart';

enum AuthPasswordChangeStatus {
  idle,
  sending,
  codeSent,
  changing,
  changed,
  failure,
}

class AuthPasswordChangeState {
  const AuthPasswordChangeState(
    this.status, {
    this.codeSent = false,
    this.errorCode,
    this.errorName,
  });
  final AuthPasswordChangeStatus status;
  final bool codeSent;
  final int? errorCode;
  final String? errorName;
}

class AuthPasswordChangeCubit extends Cubit<AuthPasswordChangeState> {
  AuthPasswordChangeCubit(this._repository)
    : super(const AuthPasswordChangeState(AuthPasswordChangeStatus.idle));
  final AuthPasswordChangeRepository _repository;

  Future<void> sendCode(String currentPassword) async {
    if (state.status == AuthPasswordChangeStatus.sending ||
        state.status == AuthPasswordChangeStatus.changing) {
      return;
    }
    emit(
      AuthPasswordChangeState(
        AuthPasswordChangeStatus.sending,
        codeSent: state.codeSent,
      ),
    );
    try {
      await _repository.sendCode(currentPassword);
      if (!isClosed) {
        emit(
          const AuthPasswordChangeState(
            AuthPasswordChangeStatus.codeSent,
            codeSent: true,
          ),
        );
      }
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          AuthPasswordChangeState(
            AuthPasswordChangeStatus.failure,
            codeSent: state.codeSent,
            errorCode: error.response?.statusCode,
            errorName: (error.response?.data is Map)
                ? (error.response!.data as Map)['code']?.toString()
                : null,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          AuthPasswordChangeState(
            AuthPasswordChangeStatus.failure,
            codeSent: state.codeSent,
          ),
        );
      }
    }
  }

  Future<void> change(
    String currentPassword,
    String code,
    String password,
  ) async {
    if (state.status == AuthPasswordChangeStatus.changing || !state.codeSent) {
      return;
    }
    emit(
      const AuthPasswordChangeState(
        AuthPasswordChangeStatus.changing,
        codeSent: true,
      ),
    );
    try {
      await _repository.change(currentPassword, code, password);
      if (!isClosed) {
        emit(
          const AuthPasswordChangeState(
            AuthPasswordChangeStatus.changed,
            codeSent: true,
          ),
        );
      }
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          AuthPasswordChangeState(
            AuthPasswordChangeStatus.failure,
            codeSent: true,
            errorCode: error.response?.statusCode,
            errorName: (error.response?.data is Map)
                ? (error.response!.data as Map)['code']?.toString()
                : null,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const AuthPasswordChangeState(
            AuthPasswordChangeStatus.failure,
            codeSent: true,
          ),
        );
      }
    }
  }
}
