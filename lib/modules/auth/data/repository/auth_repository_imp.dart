import 'package:transit/modules/shipment_statuses/data/models/shipment_status_model.dart';
import 'package:transit/core/logger/app_logger.dart';
// implment the AuthRepositoryImp class here

import 'package:transit/modules/auth/data/datasource/auth_local_data_source.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/data/datasource/auth_remote_data_source.dart';
import 'package:transit/modules/auth/data/model/auth_register.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';
import 'package:transit/modules/auth/domain/repository/auth_repository.dart';

class AuthRepositoryImp implements AuthRepository {
  final Future<List<ShipmentStatusModel>> Function(AuthResponseModel)?
  shipmentStatusSnapshot;
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  AuthRepositoryImp({
    this.shipmentStatusSnapshot,
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthResponseModel> loginUser(String userName, String password) async {
    final response = await remoteDataSource.loginUser(userName, password);
    return _persistLogin(response);
  }

  @override
  Future<AuthResponseModel> loginGoogle(String idToken) async {
    final response = await remoteDataSource.loginGoogle(idToken);
    return _persistLogin(response);
  }

  Future<AuthResponseModel> _persistLogin(AuthResponseModel response) async {
    // A successful login is not complete until its full snapshot is safely
    // stored. Propagate persistence failures instead of running with a token
    // that will disappear on restart.
    try {
      final statuses = await _statuses(response);
      if (statuses == null) {
        await localDataSource.saveAuth(response);
      } else {
        await localDataSource.saveAuth(
          response,
          shipmentStatusSnapshot: statuses,
        );
      }
    } on AuthContractFailure {
      rethrow;
    } catch (_) {
      throw const AuthContractFailure('database');
    }
    return response;
  }

  @override
  Future<AuthResponseModel> registerTenant(AuthRegister authRegister) async {
    final response = await remoteDataSource.registerTenant(authRegister);
    try {
      final statuses = await _statuses(response);
      if (statuses == null) {
        await localDataSource.saveAuth(response);
      } else {
        await localDataSource.saveAuth(
          response,
          shipmentStatusSnapshot: statuses,
        );
      }
    } on AuthContractFailure {
      rethrow;
    } catch (_) {
      throw const AuthContractFailure('database');
    }
    return response;
  }

  Future<List<ShipmentStatusModel>?> _statuses(
    AuthResponseModel response,
  ) async {
    final load = shipmentStatusSnapshot;
    if (load == null) return null;
    try {
      final rows = await load(response).timeout(const Duration(seconds: 4));
      if (rows.any(
        (s) =>
            s.tenantId != response.tenant.id ||
            s.syncUuid.length != 36 ||
            s.name.trim().isEmpty ||
            s.name.length > 100 ||
            s.code.trim().isEmpty ||
            s.code.length > 50 ||
            s.sortOrder < 0,
      )) {
        throw const FormatException('invalid_status_snapshot');
      }
      return rows;
    } catch (_) {
      AppLogger.warning(
        'Shipment bootstrap GET unavailable; using local statuses',
      );
      return null;
    }
  }

  @override
  Future<TenantModel> getCompany() async {
    return await remoteDataSource.getCompany();
  }

  @override
  Future<TenantModel> updateCompany(TenantModel tenant) async {
    return await remoteDataSource.updateCompany(tenant);
  }
}
