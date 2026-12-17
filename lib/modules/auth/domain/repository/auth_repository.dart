// implement the AuthRepository interface here

import 'package:transit/modules/auth/data/model/auth_register.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';

abstract class AuthRepository {
  // register tenant
  Future<AuthResponseModel> registerTenant(AuthRegister authRegister);
  // login user
  Future<AuthResponseModel> loginUser(String userName, String password);
  Future<AuthResponseModel> loginGoogle(String idToken) =>
      throw UnimplementedError('Google sign-in is not available');
  // get current authenticated user's company
  Future<TenantModel> getCompany();
  // update current authenticated user's company
  Future<TenantModel> updateCompany(TenantModel tenant);
}
