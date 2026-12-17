import 'package:drift/drift.dart';
import 'package:transit/core/database/tables/branch_table.dart';
import 'package:transit/core/database/tables/tenants_table.dart.dart';
import 'package:transit/core/database/tables/users_table.dart';
import 'package:transit/core/sync/sync_operation.dart';
import 'package:transit/core/sync/sync_status.dart';

@DataClassName('BranchUser')
class BranchUsers extends Table {
  IntColumn get id => integer()();

  IntColumn get tenantId =>
      integer().references(Tenants, #id, onDelete: KeyAction.cascade)();

  IntColumn get branchId =>
      integer().references(Branches, #id, onDelete: KeyAction.cascade)();

  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();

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
  List<Set<Column>> get uniqueKeys => [
    {branchId, userId},
  ];

  @override
  List<String> get customConstraints => [
    """
        CHECK (
          sync_status IN ('pending', 'synced', 'failed')
        )
        """,
  ];
}
