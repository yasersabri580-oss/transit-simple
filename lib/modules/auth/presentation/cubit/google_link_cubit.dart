import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/modules/auth/data/google_identity_service.dart';
import 'package:transit/modules/auth/data/google_link_repository.dart';

enum GoogleLinkFailure {
  password,
  unavailable,
  emailUnavailable,
  account,
  alreadyLinked,
  googleSignIn,
  network,
  unknown,
}

class GoogleLinkState {
  const GoogleLinkState({
    this.loading = false,
    this.linked = false,
    this.error = false,
    this.failure,
  });
  final bool loading;
  final bool linked;
  final bool error;
  final GoogleLinkFailure? failure;
}

class GoogleLinkCubit extends Cubit<GoogleLinkState> {
  GoogleLinkCubit(this.repository, this.identity)
    : super(const GoogleLinkState());
  final GoogleLinkRepository repository;
  final GoogleIdentityService identity;

  Future<void> load() async {
    emit(GoogleLinkState(loading: true, linked: state.linked));
    try {
      emit(GoogleLinkState(linked: await repository.status()));
    } catch (error) {
      _logFailure('status', error);
      emit(
        GoogleLinkState(
          linked: state.linked,
          error: true,
          failure: _failureFrom(error),
        ),
      );
    }
  }

  Future<void> link(String password) async {
    if (state.loading || password.isEmpty) return;
    emit(GoogleLinkState(loading: true, linked: state.linked));
    var stage = 'identity';
    try {
      final token = await identity.authenticateIdToken();
      stage = 'link';
      await repository.link(token, password);
      emit(const GoogleLinkState(linked: true));
    } on GoogleIdentityFailure catch (error) {
      if (error.reason == 'canceled') {
        emit(GoogleLinkState(linked: state.linked));
      } else {
        _logFailure(stage, error);
        emit(
          GoogleLinkState(
            linked: state.linked,
            error: true,
            failure: _failureFrom(error),
          ),
        );
      }
    } catch (error) {
      _logFailure(stage, error);
      emit(
        GoogleLinkState(
          linked: state.linked,
          error: true,
          failure: _failureFrom(error),
        ),
      );
    }
  }

  Future<void> unlink(String password) async {
    if (state.loading || password.isEmpty) return;
    emit(GoogleLinkState(loading: true, linked: state.linked));
    try {
      await repository.unlink(password);
      emit(const GoogleLinkState());
    } catch (error) {
      _logFailure('unlink', error);
      emit(
        GoogleLinkState(
          linked: state.linked,
          error: true,
          failure: _failureFrom(error),
        ),
      );
    }
  }

  void _logFailure(String stage, Object error) {
    AppLogger.warning(
      'Google account operation failed',
      meta: {
        'stage': stage,
        'failure': _failureFrom(error).name,
        'errorType': error.runtimeType.toString(),
        if (error is DioException) 'httpStatus': error.response?.statusCode,
      },
    );
  }

  GoogleLinkFailure _failureFrom(Object error) {
    if (error is GoogleIdentityFailure) return GoogleLinkFailure.googleSignIn;
    if (error is! DioException) return GoogleLinkFailure.unknown;
    final body = error.response?.data;
    final details = body is Map ? body['error'] : null;
    final code = details is Map ? details['code'] : null;
    return switch (code) {
      'CURRENT_PASSWORD_INVALID' => GoogleLinkFailure.password,
      'GOOGLE_UNAVAILABLE' => GoogleLinkFailure.unavailable,
      'EMAIL_UNAVAILABLE' => GoogleLinkFailure.emailUnavailable,
      'GOOGLE_LINK_DENIED' => GoogleLinkFailure.account,
      'GOOGLE_ALREADY_LINKED' => GoogleLinkFailure.alreadyLinked,
      'GOOGLE_INVALID' => GoogleLinkFailure.googleSignIn,
      _ =>
        error.response?.statusCode == 503
            ? GoogleLinkFailure.unavailable
            : error.response == null
            ? GoogleLinkFailure.network
            : GoogleLinkFailure.unknown,
    };
  }
}
