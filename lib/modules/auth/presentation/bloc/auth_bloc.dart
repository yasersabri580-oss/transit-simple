// implement bloc here

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/network/auth_change_notifier.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/modules/auth/domain/usecase/auth_usecase.dart';
import 'package:transit/modules/auth/presentation/bloc/auth_event.dart';
import 'package:transit/modules/auth/presentation/bloc/auth_state.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/data/google_identity_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final RegisterUseCase registerUseCase;
  final LoginUseCase loginUseCase;
  final GoogleIdentityService googleIdentityService;
  Completer<String?>? _googleAttempt;

  AuthBloc({
    required this.registerUseCase,
    required this.loginUseCase,
    GoogleIdentityService? googleIdentityService,
  }) : googleIdentityService = googleIdentityService ?? GoogleIdentityService(),
       super(AuthInitialState()) {
    on<RegisterTenantEvent>(_onRegisterTenantEvent);
    on<LoginEvent>(_onLoginEvent, transformer: droppable());
    on<GoogleLoginEvent>(_onGoogleLoginEvent, transformer: droppable());
    on<GoogleLoginCancelledEvent>((event, emit) => _cancelGoogle());
    on<LogoutEvent>(_onLogout);
  }

  void _cancelGoogle() {
    final attempt = _googleAttempt;
    if (attempt == null || attempt.isCompleted) return;
    attempt.complete(null);
    googleIdentityService.cancelAuthentication();
  }

  @override
  Future<void> close() {
    _cancelGoogle();
    return super.close();
  }

  Future<void> _onGoogleLoginEvent(
    GoogleLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoadingState) return;
    final attempt = Completer<String?>();
    _googleAttempt = attempt;
    emit(AuthGoogleWaitingState());
    try {
      final idToken = await Future.any<String?>([
        googleIdentityService.authenticateIdToken(),
        attempt.future,
      ]);
      // Never exchange a late token after cancellation or disposal.
      if (attempt.isCompleted || idToken == null || isClosed || emit.isDone) {
        if (!emit.isDone && !isClosed) emit(AuthInitialState());
        return;
      }
      _googleAttempt = null;
      // The server exchange persists the authenticated session atomically.
      // Cancellation is no longer offered after this point.
      emit(AuthLoadingState());
      final response = await loginUseCase.loginGoogle(idToken);
      if (!emit.isDone) emit(AuthLoginSuccessState(data: response));
    } on GoogleIdentityFailure catch (e) {
      if (emit.isDone || isClosed) return;
      if (attempt.isCompleted ||
          e.reason == 'canceled' ||
          e.reason == 'cancelled' ||
          e.reason == 'interrupted') {
        emit(AuthInitialState());
      } else {
        AppLogger.warning('Google sign-in failed', meta: {'reason': e.reason});
        emit(AuthErrorState(exception: e));
      }
    } catch (e) {
      if (emit.isDone || isClosed) return;
      if (attempt.isCompleted) {
        emit(AuthInitialState());
        return;
      }
      AppLogger.warning(
        'Google sign-in failed',
        meta: {'errorType': e.runtimeType.toString()},
      );
      emit(AuthErrorState(exception: e));
    } finally {
      if (identical(_googleAttempt, attempt)) _googleAttempt = null;
    }
  }

  Future<void> _onRegisterTenantEvent(
    RegisterTenantEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());
    try {
      final response = await registerUseCase.registerTenant(event.authRegister);
      emit(AuthRegistrationSuccessState(data: response));
    } catch (e) {
      emit(AuthErrorState(exception: e));
    }
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    if (state is AuthLoadingState) return;
    emit(AuthLoadingState());
    try {
      final response = await loginUseCase.login(event.username, event.password);
      emit(AuthLoginSuccessState(data: response));
    } on EmailVerificationRequired catch (required) {
      emit(AuthVerificationRequiredState(required.token));
    } catch (e) {
      AppLogger.error(
        'Login failed',
        meta: {'errorType': e.runtimeType.toString()},
      );
      emit(AuthErrorState(exception: e));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    _cancelGoogle();
    try {
      await sl<AuthChangeNotifier>().notifyLogout();
    } catch (e) {
      AppLogger.warning(
        'Failed to clear auth session on logout',
        meta: {'errorType': e.runtimeType.toString()},
      );
      emit(AuthErrorState(exception: e));
      return;
    }
    emit(AuthInitialState());
  }
}
