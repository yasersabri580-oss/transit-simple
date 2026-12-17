import 'package:drift/drift.dart';
import 'package:transit/core/database/tables/tenants_table.dart.dart';
import 'package:transit/core/sync/sync_action.dart';
import 'package:transit/core/sync/sync_status.dart';

enum UserStatus { active, inactive, blocked }

extension UserStatusExtension on UserStatus {
  String get value {
    switch (this) {
      case UserStatus.active:
        return 'active';
      case UserStatus.inactive:
        return 'inactive';
      case UserStatus.blocked:
        return 'blocked';
    }
  }
}

@DataClassName('AppUser')
class Users extends Table {
  IntColumn get id => integer()();

  IntColumn get tenantId => integer().nullable().references(
    Tenants,
    #id,
    onDelete: KeyAction.setNull,
  )();

  // The server owns FK validation. Keep unresolved UUIDs through initial sync.
  TextColumn get partyUuid => text().nullable()();

  TextColumn get name => text().withLength(min: 1, max: 200)();

  TextColumn get username => text().withLength(max: 100).nullable()();

  TextColumn get email => text().withLength(max: 150).nullable()();

  TextColumn get phone => text().withLength(max: 50).nullable()();
  TextColumn get role =>
      text().withLength(max: 50).withDefault(Constant('user'))();

  TextColumn get status =>
      textEnum<UserStatus>().withDefault(const Constant('active'))();

  DateTimeColumn get lastLoginAt => dateTime().nullable()();

  TextColumn get syncUuid => text().withLength(min: 36, max: 36).unique()();

  TextColumn get syncStatus =>
      textEnum<SyncStatus>().withDefault(const Constant('pending'))();

  TextColumn get syncAction =>
      textEnum<SyncAction>().withDefault(const Constant('insert'))();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    """
        CHECK (
          status IN ('active', 'inactive', 'blocked')
        )
        """,
    """
        CHECK (
          sync_status IN ('pending', 'synced', 'failed')
        )
        """,
  ];
}
