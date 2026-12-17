import 'package:drift/drift.dart';
import 'package:transit/core/database/tables/tenants_table.dart.dart';

import 'users_table.dart';
import 'roles_table.dart';

/// Many-to-many pivot: user <-> role.
/// ⚠ Add [UserRoles] to @DriftDatabase(tables: [..., UserRoles])
class UserRoles extends Table {
  IntColumn get tenantId =>
      integer().references(Tenants, #id, onDelete: KeyAction.cascade)();
  TextColumn get userSyncUuid =>
      text().references(Users, #syncUuid, onDelete: KeyAction.cascade)();
  TextColumn get roleSyncUuid =>
      text().references(Roles, #syncUuid, onDelete: KeyAction.cascade)();

  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  TextColumn get syncUuid => text().nullable().unique()();

  /// Sync state machine value (pending, synced, conflict, deleted, failed).
  /// Defaults to [pending].
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  /// The pending operation to push to the server (create / update / delete / none).
  /// Defaults to [create] so that new local records are immediately
  /// recognised as needing a POST.
  TextColumn get syncAction => text().withDefault(const Constant('insert'))();

  @override
  Set<Column> get primaryKey => {userSyncUuid, roleSyncUuid, tenantId};
}
