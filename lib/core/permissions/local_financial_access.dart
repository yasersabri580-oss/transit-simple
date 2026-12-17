import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'app_access_policy.dart';

class FinancialPermissionDenied implements Exception {
  const FinancialPermissionDenied();
  @override
  String toString() => 'permission_denied';
}

class LocalFinancialAccess {
  final AppDatabase db;
  final TenantManager auth;
  const LocalFinancialAccess(this.db, this.auth);
  Future<void> require(String permission, int tenantId, int? branchId) async {
    await requireScope(tenantId, branchId);
    if (permission == 'finance.draft' || permission == 'finance.create') return;
    final actual = switch (permission) {
      'finance.view' => 'report.financial',
      'finance.configure' => 'account.create',
      'finance.correct' => 'settlement.correct',
      'finance.reconcile' => 'treasury.count',
      _ => permission,
    };
    if (!auth.can(actual)) throw const FinancialPermissionDenied();
  }

  Future<void> requireScope(int tenantId, int? branchId) async {
    try {
      await AppAccessPolicy(db, auth).require(tenantId, branchId);
    } on AppAccessDenied {
      throw const FinancialPermissionDenied();
    }
  }
}
