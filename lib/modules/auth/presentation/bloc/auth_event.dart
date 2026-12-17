// implementation of auth state here

import 'package:transit/modules/auth/data/model/auth_register.dart';

class AuthEvent {}

class RegisterTenantEvent extends AuthEvent {
  AuthRegister authRegister;
  RegisterTenantEvent({required this.authRegister});
}

class LoginEvent extends AuthEvent {
  final String username;
  final String password;
  LoginEvent({required this.username, required this.password});
}

class GoogleLoginEvent extends AuthEvent {}

class GoogleLoginCancelledEvent extends AuthEvent {}

class LogoutEvent extends AuthEvent {}
