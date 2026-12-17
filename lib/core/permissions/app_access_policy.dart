import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/manager/tenant_manager.dart';

class AppAccessDenied implements Exception {
  const AppAccessDenied();
  @override
  String toString() => 'permission_denied';
}

/// Local access uses the persisted authenticated scope and permission snapshot.
/// The Go server independently checks every protected request.
class AppAccessPolicy {
  const AppAccessPolicy(this.db, this.auth);
  final AppDatabase db;
  final TenantManager auth;
  Future<void> require(int tenantId, int? branchId) async {
    final branch = auth.branch;
    final token = auth.token;
    if (!auth.hasValidSession ||
        auth.currentUser?.tenantId != tenantId ||
        auth.tenant?.id != tenantId ||
        branch == null ||
        !branch.isActive ||
        branch.deletedAt != null ||
        branch.tenantId != tenantId ||
        branch.id != branchId) {
      throw const AppAccessDenied();
    }
    final stored =
        await (db.select(db.branches)..where(
              (b) =>
                  b.id.equals(branch.id) &
                  b.tenantId.equals(tenantId) &
                  b.isActive.equals(true) &
                  b.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (stored == null ||
        stored.syncUuid != branch.syncUuid ||
        auth.token != token ||
        auth.branch?.id != branch.id) {
      throw const AppAccessDenied();
    }
  }

  Future<void> requirePermission(String permission) async {
    final tenant = auth.tenant?.id;
    if (tenant == null) throw const AppAccessDenied();
    await require(tenant, auth.branch?.id);
    if (!auth.can(permission)) throw const AppAccessDenied();
  }
}
