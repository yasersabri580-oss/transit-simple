import 'package:drift/drift.dart';

class Permissions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(max: 150)();
  TextColumn get module => text().withLength(max: 100)();
  TextColumn get action => text().withLength(max: 100)();
  TextColumn get displayName => text().nullable()();
  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  IntColumn get syncUuid => integer().nullable()();

  /// Sync state machine value (pending, synced, conflict, deleted, failed).
  /// Defaults to [pending].
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  /// The pending operation to push to the server (create / update / delete / none).
  /// Defaults to [create] so that new local records are immediately
  /// recognised as needing a POST.
  TextColumn get syncAction => text().withDefault(const Constant('insert'))();
  @override
  List<Set<Column>> get uniqueKeys => [
    {name},
  ];
}
