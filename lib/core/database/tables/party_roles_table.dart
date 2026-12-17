import 'package:drift/drift.dart';
import 'package:transit/core/database/tables/parties_table.dart';
import 'package:transit/core/database/tables/tenants_table.dart.dart';

@DataClassName('PartyRoleRow')
class PartyRoles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tenantId =>
      integer().references(Tenants, #id, onDelete: KeyAction.cascade)();
  TextColumn get partyId =>
      text().references(Parties, #syncUuid, onDelete: KeyAction.cascade)();
  TextColumn get role => text().withLength(min: 1, max: 50)();
  TextColumn get syncUuid => text().withLength(min: 36, max: 36).unique()();
  IntColumn get serverVersion => integer().withDefault(const Constant(0))();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  TextColumn get syncAction => text().withDefault(const Constant('insert'))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (sync_uuid != party_id)',
    "CHECK (sync_status IN ('pending', 'synced', 'failed', 'conflict', 'deleted'))",
    "CHECK (sync_action IN ('insert', 'update', 'delete', 'none'))",
  ];
}
