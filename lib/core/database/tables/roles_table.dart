import 'package:drift/drift.dart';
import 'package:transit/core/database/tables/tenants_table.dart.dart';

class Roles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tenantId =>
      integer().references(Tenants, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(max: 100)();
  TextColumn get displayName => text().nullable()();
  TextColumn get description => text().nullable()();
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
  List<Set<Column>> get uniqueKeys => [
    {tenantId, name},
  ];
}
