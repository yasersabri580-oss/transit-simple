import 'dart:convert';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/shipment_statuses/data/models/shipment_status_model.dart';
import 'package:transit/modules/auth/data/model/auth_currency_snapshot.dart';
import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';
import 'package:transit/modules/auth/data/model/auth_session_model.dart';
import 'package:transit/modules/auth/data/model/auth_user_model.dart';
import 'package:transit/modules/auth/data/model/branch_model.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';
import 'package:transit/modules/users/accessibility/data/models/accessbility_response_model.dart';
import 'package:transit/modules/users/accessibility/data/models/permission_model.dart';
import 'package:transit/modules/users/accessibility/data/models/role_model.dart';
import 'package:transit/modules/users/accessibility/data/models/role_permission_model.dart';
import 'package:transit/modules/users/accessibility/data/models/user_role_model.dart';

class AuthLocalDataSource {
  final AppDatabase db;

  AuthLocalDataSource({required this.db});

  /// Atomically replaces the active session and stores the complete login
  /// response in Drift.
  Future<void> saveAuth(
    AuthResponseModel auth, {
    List<ShipmentStatusModel>? shipmentStatusSnapshot,
    String? expectedToken,
  }) => db.replaceAuth(
    auth,
    shipmentStatusSnapshot: shipmentStatusSnapshot,
    expectedToken: expectedToken,
  );

  /// Retrieves the stored authentication session.
  ///
  /// Returns null if no session exists.
  Future<AuthResponseModel?> getAuth() async {
    try {
      final auth = await _readAuth();
      auth?.validate();
      return auth;
    } on FormatException {
      await clearAuth();
      return null;
    } on TypeError {
      await clearAuth();
      return null;
    } on AuthContractFailure {
      await clearAuth();
      return null;
    }
  }

  Future<AuthResponseModel?> _readAuth() async {
    final sessionRow =
        await (db.select(db.authSessions)
              ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    if (sessionRow == null) return null;

    final userRow =
        await (db.select(db.users)
              ..where((row) => row.syncUuid.equals(sessionRow.userUuid)))
            .getSingleOrNull();
    if (userRow == null || userRow.tenantId == null) return null;

    final tenantRow = await (db.select(
      db.tenants,
    )..where((row) => row.id.equals(userRow.tenantId!))).getSingleOrNull();
    if (tenantRow == null) return null;

    final currencyRows = await (db.select(
      db.currencies,
    )..where((c) => c.deletedAt.isNull())).get();
    final branchRows = await (db.select(
      db.branches,
    )..where((row) => row.tenantId.equals(tenantRow.id))).get();

    final roleRows = await (db.select(
      db.roles,
    )..where((row) => row.tenantId.equals(tenantRow.id))).get();
    final userRoleRows =
        await (db.select(db.userRoles)..where(
              (row) =>
                  row.tenantId.equals(tenantRow.id) &
                  row.userSyncUuid.equals(userRow.syncUuid),
            ))
            .get();
    final rolePermissionRows = await (db.select(
      db.rolePermissions,
    )..where((row) => row.tenantId.equals(tenantRow.id))).get();
    final permissionRows = await db.select(db.permissions).get();

    final metadataValue = (await db.getAppSetting(
      'auth.authorization.${tenantRow.id}.${userRow.syncUuid}',
    ))?.value;
    final metadata = metadataValue == null
        ? <String, dynamic>{}
        : jsonDecode(metadataValue) as Map<String, dynamic>;
    final visible = (metadata['visible_branches'] as List?)
        ?.whereType<String>()
        .toSet();
    return AuthResponseModel(
      ownerUserUuid: metadata['owner_user_uuid'] as String?,
      authorizationRevision:
          (metadata['authorization_revision'] as num?)?.toInt() ?? 0,
      session: AuthSessionModel.fromDrift(
        sessionRow,
        branchUuid: metadata['active_branch_uuid'] as String?,
      ),
      membershipBranchUuid: metadata['membership_branch_uuid'] as String?,
      user: AuthUserModel(
        id: userRow.id,
        syncUuid: userRow.syncUuid,
        username: userRow.username,
        email: userRow.email,
        phone: userRow.phone,
        name: userRow.name,
        status: userRow.status.name,
        role: userRow.role,
        partyUuid: userRow.partyUuid,
        tenantId: tenantRow.id,
        tenantSyncUuid: tenantRow.syncUuid,
        lastLoginAt: userRow.lastLoginAt,
        syncStatus: userRow.syncStatus.name,
      ),
      tenant: TenantModel.fromDrift(
        tenantRow,
        branches: branchRows
            .where(
              (b) => visible == null
                  ? b.isMain || branchRows.length == 1
                  : visible.contains(b.syncUuid),
            )
            .map(BranchModel.fromDrift)
            .toList(),
        hasAdditionalBranches: metadata['has_additional_branches'] as bool?,
        currencies: currencyRows.map(AuthCurrencySnapshot.fromDrift).toList(),
      ),
      accessibilityResponse: AccessbilityResponseModel(
        permissions: permissionRows.map(PermissionModel.fromDrift).toList(),
        roles: roleRows.map(RoleModel.fromDrift).toList(),
        userRoles: userRoleRows.map(UserRoleModel.fromDrift).toList(),
        rolePermissions: rolePermissionRows
            .map(RolePermissionModel.fromDrift)
            .toList(),
      ),
    );
  }

  Future<({Branch? branch, BranchUser? branchUser})> getBranchContext({
    required int tenantId,
    required int userId,
    required String? activeBranchUuid,
  }) async {
    final branchUser =
        await (db.select(db.branchUsers)..where(
              (row) =>
                  row.tenantId.equals(tenantId) &
                  row.userId.equals(userId) &
                  row.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (branchUser == null) return (branch: null, branchUser: null);

    final branch =
        await (db.select(db.branches)..where(
              (row) =>
                  (activeBranchUuid == null
                      ? row.id.equals(branchUser.branchId)
                      : row.syncUuid.equals(activeBranchUuid)) &
                  row.tenantId.equals(tenantId) &
                  row.isActive.equals(true) &
                  row.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    // A pre-branch cached session is accepted only in its original main
    // workspace or in a database that has a single legacy branch row.
    if (activeBranchUuid == null && branch?.isMain == false) {
      final others =
          await (db.select(db.branches)..where(
                (b) =>
                    b.tenantId.equals(tenantId) &
                    b.id.equals(branchUser.branchId).not(),
              ))
              .get();
      if (others.isNotEmpty) return (branch: null, branchUser: branchUser);
    }
    return (branch: branch, branchUser: branchUser);
  }

  /// Returns only the access token.
  ///
  /// Useful for API interceptors.
  Future<String?> getAccessToken() async {
    final auth = await getAuth();
    if (auth == null || !auth.session.expiresAt.isAfter(DateTime.now())) {
      return null;
    }
    final token = auth.session.token.trim();
    return token.isEmpty ? null : token;
  }

  /// Clears the stored authentication session.
  ///
  /// Use this on logout.
  Future<void> clearAuth({String? token}) =>
      (db.delete(db.authSessions)..where(
            (s) => token == null ? const Constant(true) : s.token.equals(token),
          ))
          .go();

  /// Checks whether a user is logged in.
  Future<bool> isLoggedIn() async {
    final auth = await getAuth();
    return auth != null &&
        auth.session.token.trim().isNotEmpty &&
        auth.session.expiresAt.isAfter(DateTime.now());
  }
}
