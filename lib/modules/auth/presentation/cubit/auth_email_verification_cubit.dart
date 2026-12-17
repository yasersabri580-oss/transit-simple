import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/auth/data/auth_email_verification_repository.dart';

enum AuthEmailVerificationStatus { idle, busy, done, failure }

class AuthEmailVerificationState {
  const AuthEmailVerificationState(this.status, this.token, {this.errorCode});
  final AuthEmailVerificationStatus status;
  final String token;
  final int? errorCode;
}

class AuthEmailVerificationCubit extends Cubit<AuthEmailVerificationState> {
  AuthEmailVerificationCubit(this._repository, String token)
    : super(
        AuthEmailVerificationState(AuthEmailVerificationStatus.idle, token),
      );
  final AuthEmailVerificationRepository _repository;

  Future<void> verify(String code) async {
    if (state.status == AuthEmailVerificationStatus.busy ||
        state.token.length != 43) {
      return;
    }
    emit(
      AuthEmailVerificationState(AuthEmailVerificationStatus.busy, state.token),
    );
    try {
      await _repository.verify(state.token, code);
      if (!isClosed) {
        emit(
          AuthEmailVerificationState(
            AuthEmailVerificationStatus.done,
            state.token,
          ),
        );
      }
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          AuthEmailVerificationState(
            AuthEmailVerificationStatus.failure,
            state.token,
            errorCode: error.response?.statusCode,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          AuthEmailVerificationState(
            AuthEmailVerificationStatus.failure,
            state.token,
          ),
        );
      }
    }
  }

  Future<void> resend() async {
    if (state.status == AuthEmailVerificationStatus.busy ||
        state.token.length != 43) {
      return;
    }
    emit(
      AuthEmailVerificationState(AuthEmailVerificationStatus.busy, state.token),
    );
    try {
      final next = await _repository.resend(state.token);
      if (!isClosed) {
        emit(
          AuthEmailVerificationState(AuthEmailVerificationStatus.idle, next),
        );
      }
    } on DioException catch (error) {
      if (!isClosed) {
        emit(
          AuthEmailVerificationState(
            AuthEmailVerificationStatus.failure,
            state.token,
            errorCode: error.response?.statusCode,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          AuthEmailVerificationState(
            AuthEmailVerificationStatus.failure,
            state.token,
          ),
        );
      }
    }
  }
}
