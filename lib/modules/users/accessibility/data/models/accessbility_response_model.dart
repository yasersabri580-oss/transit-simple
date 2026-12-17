// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:transit/modules/users/accessibility/data/models/permission_model.dart';
import 'package:transit/modules/users/accessibility/data/models/role_model.dart';
import 'package:transit/modules/users/accessibility/data/models/role_permission_model.dart';
import 'package:transit/modules/users/accessibility/data/models/user_role_model.dart';

class AccessbilityResponseModel {
  final List<PermissionModel> permissions;
  final List<RoleModel> roles;
  final List<UserRoleModel> userRoles;
  final List<RolePermissionModel> rolePermissions;

  AccessbilityResponseModel({
    required this.permissions,
    required this.roles,
    required this.userRoles,
    required this.rolePermissions,
  });

  AccessbilityResponseModel copyWith({
    List<PermissionModel>? permissions,
    List<RoleModel>? roles,
    List<UserRoleModel>? userRoles,
    List<RolePermissionModel>? rolePermissions,
  }) {
    return AccessbilityResponseModel(
      permissions: permissions ?? this.permissions,
      roles: roles ?? this.roles,
      userRoles: userRoles ?? this.userRoles,
      rolePermissions: rolePermissions ?? this.rolePermissions,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'permissions': permissions.map((x) => x.toMap()).toList(),
      'roles': roles.map((x) => x.toMap()).toList(),
      'userRoles': userRoles.map((x) => x.toMap()).toList(),
      'rolePermissions': rolePermissions.map((x) => x.toMap()).toList(),
    };
  }

  factory AccessbilityResponseModel.fromMap(Map<String, dynamic> map) {
    List<Map<String, dynamic>> mapsFor(String camelKey, String snakeKey) {
      final raw = map[camelKey] ?? map[snakeKey];
      if (raw is! List) return const [];
      return raw.whereType<Map>().map((item) {
        return item.map((key, value) => MapEntry(key.toString(), value));
      }).toList();
    }

    return AccessbilityResponseModel(
      permissions: mapsFor(
        'permissions',
        'permissions',
      ).map(PermissionModel.fromMap).toList(),
      roles: mapsFor('roles', 'roles').map(RoleModel.fromMap).toList(),
      userRoles: mapsFor(
        'userRoles',
        'user_roles',
      ).map(UserRoleModel.fromMap).toList(),
      rolePermissions: mapsFor(
        'rolePermissions',
        'role_permissions',
      ).map(RolePermissionModel.fromMap).toList(),
    );
  }

  String toJson() => json.encode(toMap());

  factory AccessbilityResponseModel.fromJson(String source) =>
      AccessbilityResponseModel.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );

  @override
  String toString() {
    return 'AccessbilityResponseModel(permissions: $permissions, roles: $roles, userRoles: $userRoles, rolePermissions: $rolePermissions)';
  }

  @override
  bool operator ==(covariant AccessbilityResponseModel other) {
    if (identical(this, other)) return true;

    return listEquals(other.permissions, permissions) &&
        listEquals(other.roles, roles) &&
        listEquals(other.userRoles, userRoles) &&
        listEquals(other.rolePermissions, rolePermissions);
  }

  @override
  int get hashCode {
    return permissions.hashCode ^
        roles.hashCode ^
        userRoles.hashCode ^
        rolePermissions.hashCode;
  }
}
