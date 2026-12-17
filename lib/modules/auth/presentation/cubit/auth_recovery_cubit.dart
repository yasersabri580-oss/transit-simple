import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/auth/data/auth_recovery_repository.dart';

enum AuthRecoveryStatus { idle, sending, sent, resetting, reset, failure }

class AuthRecoveryState {
  const AuthRecoveryState(this.status, {this.errorCode});
  final AuthRecoveryStatus status;
  final int? errorCode;
}

class AuthRecoveryCubit extends Cubit<AuthRecoveryState> {
  AuthRecoveryCubit(this._repository)
    : super(const AuthRecoveryState(AuthRecoveryStatus.idle));

  final AuthRecoveryRepository _repository;

  Future<void> request(String email) async {
    if (state.status == AuthRecoveryStatus.sending) return;
    emit(const AuthRecoveryState(AuthRecoveryStatus.sending));
    try {
      await _repository.request(email);
      if (!isClosed) emit(const AuthRecoveryState(AuthRecoveryStatus.sent));
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          AuthRecoveryState(
            AuthRecoveryStatus.failure,
            errorCode: error.response?.statusCode,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(const AuthRecoveryState(AuthRecoveryStatus.failure));
    }
  }

  Future<void> reset(String token, String password) async {
    if (state.status == AuthRecoveryStatus.resetting) return;
    emit(const AuthRecoveryState(AuthRecoveryStatus.resetting));
    try {
      await _repository.reset(token, password);
      if (!isClosed) emit(const AuthRecoveryState(AuthRecoveryStatus.reset));
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          AuthRecoveryState(
            AuthRecoveryStatus.failure,
            errorCode: error.response?.statusCode,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(const AuthRecoveryState(AuthRecoveryStatus.failure));
    }
  }
}
