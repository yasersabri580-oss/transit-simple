//implement auth state here
import 'package:equatable/equatable.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';

class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {}

class AuthLoadingState extends AuthState {}

/// Waiting for the external/native Google identity UI, before server login.
class AuthGoogleWaitingState extends AuthLoadingState {}

/// Emitted after a successful registration.
class AuthRegistrationSuccessState extends AuthState {
  final AuthResponseModel data;
  AuthRegistrationSuccessState({required this.data});
  @override
  List<Object?> get props => [data];
}

/// Emitted after a successful login.
class AuthLoginSuccessState extends AuthState {
  final AuthResponseModel data;
  AuthLoginSuccessState({required this.data});
  @override
  List<Object?> get props => [data];
}

class AuthVerificationRequiredState extends AuthState {
  AuthVerificationRequiredState(this.token);
  final String token;
  @override
  List<Object?> get props => [token];
}

/// Generic success state (kept for backward compatibility).
class AuthSuccessState extends AuthState {
  final dynamic data;
  AuthSuccessState({this.data});
  @override
  List<Object?> get props => [data];
}

class AuthErrorState extends AuthState {
  final Object exception;

  /// Human-readable representation of the error (for logging / generic toasts).
  String get error => exception.toString();

  AuthErrorState({required this.exception});
  @override
  List<Object?> get props => [exception];
}
