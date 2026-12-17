import 'package:transit/core/permissions/permission_catalog.dart';
import 'package:transit/core/permissions/permission_dependencies.dart';
import 'auth_contract.dart';
import 'package:transit/modules/auth/data/model/auth_session_model.dart';
import 'package:transit/modules/auth/data/model/auth_user_model.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';
import 'package:transit/modules/auth/domain/entity/auth_response_entity.dart';
import 'package:transit/modules/users/accessibility/data/models/accessbility_response_model.dart';

class AuthResponseModel extends AuthResponseEntity {
  AuthResponseModel({
    required super.user,
    required super.session,
    required super.tenant,
    required super.accessibilityResponse,
    this.ownerUserUuid,
    this.membershipBranchUuid,
    this.authorizationRevision = 0,
    this.offlineAuthorizations = const [],
  });

  final String? ownerUserUuid;
  final String? membershipBranchUuid;
  String? get activeBranchUuid => (session as AuthSessionModel).branchUuid;
  final int authorizationRevision;
  final List<Map<String, dynamic>> offlineAuthorizations;
  Set<String> get effectivePermissionNames {
    final access = accessibilityResponse;
    final activeRoles = access.roles
        .where(
          (r) =>
              r.tenantId == user.tenantId &&
              r.deletedAt == null &&
              (r.name != 'admin' || ownerUserUuid == user.syncUuid),
        )
        .map((r) => r.syncUuid)
        .toSet();
    final assigned = access.userRoles
        .where(
          (r) =>
              r.tenantId == user.tenantId &&
              r.userSyncUuid == user.syncUuid &&
              r.deletedAt == null &&
              activeRoles.contains(r.roleSyncUuid),
        )
        .map((r) => r.roleSyncUuid)
        .toSet();
    final ids = access.rolePermissions
        .where(
          (p) =>
              p.tenantId == user.tenantId &&
              p.deletedAt == null &&
              assigned.contains(p.roleSyncUuid),
        )
        .map((p) => p.permissionId)
        .toSet();
    return effectivePermissions(
      access.permissions
          .where(
            (p) =>
                p.deletedAt == null &&
                isEffectiveTransityPermission(p.name) &&
                (ownerUserUuid == user.syncUuid || ids.contains(p.id)),
          )
          .map((p) => p.name)
          .toSet(),
    );
  }

  Map<String, dynamic> get authorizationMetadata => {
    'owner_user_uuid': ownerUserUuid,
    'membership_branch_uuid': membershipBranchUuid,
    'active_branch_uuid': activeBranchUuid,
    'visible_branches': (tenant as TenantModel).branches
        ?.map((b) => b.syncUuid)
        .toList(),
    'has_additional_branches': (tenant as TenantModel).hasAdditionalBranches,
    'authorization_revision': authorizationRevision,
    'effective_permissions': effectivePermissionNames.toList(),
  };

  factory AuthResponseModel.fromMap(Map<String, dynamic> map) {
    try {
      if (map['success'] == false) {
        throw const AuthContractFailure('server_rejected');
      }
      if (map.containsKey('data')) map = AuthValues.map(map['data']);
      final user = AuthUserModel.fromMap(_asMap(map['user']));
      final accessMetadata = _asMap(map['access']);
      return AuthResponseModel(
        membershipBranchUuid: AuthValues.text(
          _asMap(map['user'])['branch_uuid'],
        ),
        ownerUserUuid: AuthValues.text(
          _asMap(map['tenant'])['owner_user_uuid'],
        ),
        authorizationRevision: _asInt(accessMetadata['authorization_revision']),
        offlineAuthorizations: _asMapList(
          accessMetadata['offline_authorizations'],
        ),
        session: AuthSessionModel.fromMap({
          ..._asMap(map['session']),
          'user_uuid':
              AuthValues.text(_asMap(map['session'])['user_uuid']) ??
              user.syncUuid,
        }),
        user: user,
        tenant: TenantModel.fromMap(_asMap(map['tenant'])),
        accessibilityResponse: AccessbilityResponseModel.fromMap(
          _normalizeAccess(
            map['access'] ??
                map['accessibility_response'] ??
                map['accessibility'],
          ),
        ),
      );
    } catch (e) {
      if (e is AuthContractFailure) rethrow;
      throw const AuthContractFailure('malformed_response');
    }
  }

  void validate({DateTime? now}) {
    if (user.id <= 0 ||
        tenant.id <= 0 ||
        user.tenantId != tenant.id ||
        !AuthValues.uuid(user.syncUuid) ||
        (user.partyUuid != null && !AuthValues.uuid(user.partyUuid)) ||
        !AuthValues.uuid(tenant.syncUuid)) {
      throw const AuthContractFailure('identity');
    }
    if (session.userUuid != user.syncUuid ||
        session.token.trim().isEmpty ||
        session.tokenType?.toLowerCase() != 'bearer') {
      throw const AuthContractFailure('session');
    }
    if ((activeBranchUuid != null &&
            (!AuthValues.uuid(activeBranchUuid) ||
                membershipBranchUuid == null)) ||
        (membershipBranchUuid != null &&
            !AuthValues.uuid(membershipBranchUuid)) ||
        (activeBranchUuid != null &&
            membershipBranchUuid != null &&
            activeBranchUuid != membershipBranchUuid &&
            ownerUserUuid != user.syncUuid)) {
      throw const AuthContractFailure('branch_snapshot');
    }
    if (!session.expiresAt.isAfter((now ?? DateTime.now()).toUtc())) {
      throw const AuthContractFailure('expiry');
    }
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is! Map) return <String, dynamic>{};
    return value.map(
      (key, value) => MapEntry(
        key.toString(),
        value is num &&
                key != 'id' &&
                key != 'tenant_id' &&
                key != 'permission_id' &&
                key != 'sync_uuid'
            ? value.toString()
            : value,
      ),
    );
  }

  static List<Map<String, dynamic>> _asMapList(dynamic value) {
    if (value is! List) return <Map<String, dynamic>>[];
    return value.whereType<Map>().map(_asMap).toList();
  }

  static Map<String, dynamic> _normalizeAccess(dynamic value) {
    final access = _asMap(value);

    final permissions = _asMapList(access['permissions']).map((permission) {
      final name = permission['name']?.toString() ?? '';
      return <String, dynamic>{
        ...permission,
        'id': _asInt(permission['id']),
        'sync_status': AuthValues.text(permission['sync_status']) ?? 'synced',
        'sync_action': 'none',
        'display_name': AuthValues.text(permission['display_name']),
        'created_at': AuthValues.text(permission['created_at']),
        'updated_at': AuthValues.text(permission['updated_at']),
        'deleted_at': AuthValues.text(permission['deleted_at']),
        'sync_uuid': _asInt(
          permission['sync_uuid'],
          fallback: _asInt(permission['id']),
        ),
        'name': name,
        'module': permission['module']?.toString() ?? _permissionModule(name),
        'action': permission['action']?.toString() ?? _permissionAction(name),
      };
    }).toList();

    final roles = _asMapList(access['roles']).map(_normalizeRole).toList();

    final userRoles = _asMapList(access['user_roles'] ?? access['userRoles'])
        .map((userRole) {
          final role = userRole['role'];
          return <String, dynamic>{
            ...userRole,
            'created_at': AuthValues.text(userRole['created_at']),
            'updated_at': AuthValues.text(userRole['updated_at']),
            'tenant_id': _asInt(userRole['tenant_id'], fallback: -1),
            'user_uuid': userRole['user_uuid']?.toString() ?? '',
            'role_uuid': userRole['role_uuid']?.toString() ?? '',
            'sync_uuid': userRole['sync_uuid']?.toString() ?? '',
            'sync_status': userRole['sync_status']?.toString() ?? 'pending',
            'role': role is Map ? _normalizeRole(_asMap(role)) : null,
          };
        })
        .toList();

    final rolePermissions =
        _asMapList(
          access['permission_roles'] ??
              access['role_permissions'] ??
              access['rolePermissions'],
        ).map((rolePermission) {
          return <String, dynamic>{
            ...rolePermission,
            'created_at': AuthValues.text(rolePermission['created_at']),
            'updated_at': AuthValues.text(rolePermission['updated_at']),
            'deleted_at': AuthValues.text(rolePermission['deleted_at']),
            'role_uuid': rolePermission['role_uuid']?.toString() ?? '',
            'permission_id': _asInt(
              rolePermission['permission_id'],
              fallback: -1,
            ),
            'tenant_id': _asInt(rolePermission['tenant_id'], fallback: -1),
            'sync_uuid': rolePermission['sync_uuid']?.toString() ?? '',
            'sync_status':
                rolePermission['sync_status']?.toString() ?? 'pending',
          };
        }).toList();

    return <String, dynamic>{
      'permissions': permissions,
      'roles': roles,
      'user_roles': userRoles,
      'role_permissions': rolePermissions,
    };
  }

  static Map<String, dynamic> _normalizeRole(Map<String, dynamic> role) {
    return <String, dynamic>{
      ...role,
      'display_name': AuthValues.text(role['display_name']),
      'description': AuthValues.text(role['description']),
      'created_at': AuthValues.text(role['created_at']),
      'updated_at': AuthValues.text(role['updated_at']),
      'deleted_at': AuthValues.text(role['deleted_at']),
      'id': _asInt(role['id'], fallback: -1),
      'tenant_id': _asInt(role['tenant_id'], fallback: -1),
      'name': role['name']?.toString() ?? '',
      'sync_uuid': role['sync_uuid']?.toString() ?? '',
      'sync_status': role['sync_status']?.toString() ?? 'pending',
      if (role['is_system'] != null)
        'is_system': AuthValues.boolean(role['is_system']),
    };
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static String _permissionModule(String name) {
    final separator = name.indexOf('.');
    return separator == -1 ? '' : name.substring(0, separator);
  }

  static String _permissionAction(String name) {
    final separator = name.indexOf('.');
    return separator == -1 ? '' : name.substring(separator + 1);
  }
}
