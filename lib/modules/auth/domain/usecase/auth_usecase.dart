// implement auth usecase here

import 'package:flutter/foundation.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/modules/auth/data/model/auth_register.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/domain/repository/auth_repository.dart';

// ── Custom exception types ─────────────────────────────────────────────────

/// Base class for all auth-related exceptions.
sealed class AuthException implements Exception {
  const AuthException();
}

/// Thrown when offline login credentials do not match.
class OfflineLoginFailedException extends AuthException {
  const OfflineLoginFailedException();
  @override
  String toString() => 'offlineLoginFailed';
}

/// Thrown when the device has no internet and offline login is not possible.
class NoInternetConnectionException extends AuthException {
  const NoInternetConnectionException();
  @override
  String toString() => 'noInternetConnection';
}

/// Handles tenant registration and persists the complete response in Drift.
class RegisterUseCase {
  final AuthRepository authRepository;
  final AppDatabase db;

  RegisterUseCase({required this.authRepository, required this.db});

  Future<AuthResponseModel> registerTenant(AuthRegister authRegister) async {
    // The repository atomically stores the returned auth snapshot in Drift.
    final response = await authRepository.registerTenant(authRegister);
    await sl<TenantManager>().initialize();

    try {
      await db.transaction(() async {
        /*    final tenant = response.toTenantCompanion();
        final user = response.toUserCompanion(); */

        //    await db.into(db.tenants).insertOnConflictUpdate(tenant);
        //    await db.into(db.users).insertOnConflictUpdate(user);
      });
      return response;
    } catch (e, st) {
      AppLogger.error(
        'Error saving tenant and user data during registration',
        error: e,
        stackTrace: st,
        meta: {'tenantName': authRegister.tenant.tenantName},
      );
      if (kDebugMode) {
        print('Error saving registration data locally: $e');
      }
      throw Exception('Failed to save registration data locally: $e');
    }
  }
}

/// Authenticates with Go and persists its bootstrap for offline session use.
class LoginUseCase {
  final AuthRepository authRepository;
  final AppDatabase db;

  LoginUseCase({required this.authRepository, required this.db});

  Future<AuthResponseModel> login(String username, String password) async {
    final response = await authRepository.loginUser(username, password);
    await sl<TenantManager>().initialize();
    if (!sl<TenantManager>().hasValidSession) {
      throw const AuthContractFailure('database');
    }
    return response;
  }

  Future<AuthResponseModel> loginGoogle(String idToken) async {
    final response = await authRepository.loginGoogle(idToken);
    await sl<TenantManager>().initialize();
    if (!sl<TenantManager>().hasValidSession) {
      throw const AuthContractFailure('database');
    }
    return response;
  }
}

class UpdateTenantUseCase {
  final AuthRepository authRepository;
  final AppDatabase db;

  UpdateTenantUseCase({required this.authRepository, required this.db});

  Future<TenantModel> updateTenant(TenantModel tenant) async {
    final updatedFromApi = await authRepository.updateCompany(tenant);

    if (updatedFromApi.syncUuid != null &&
        updatedFromApi.syncUuid!.isNotEmpty) {
      await db
          .into(db.tenants)
          .insertOnConflictUpdate(updatedFromApi.toCompanion());

      final saved = await db.getTenantById(updatedFromApi.syncUuid!);
      if (saved == null) {
        throw StateError('Tenant ${updatedFromApi.id} was not saved locally');
      }
    }

    sl<TenantManager>().tenant = updatedFromApi;
    return updatedFromApi;
  }
}
