import 'package:transit/core/sync/sync_action.dart';
import 'package:transit/core/sync/sync_status.dart';
import 'package:transit/core/sync/syncable_entity.dart';

class UserEntity implements SyncableEntity {
  @override
  final int id;
  final String name, username, email, role, status;
  @override
  final int tenantId;
  final String? partyUuid;
  final String rawSyncStatus, rawSyncAction;
  @override
  final String? syncUuid;
  @override
  final String? createdAt, updatedAt, deletedAt;

  UserEntity({
    required this.id,
    required this.name,
    required this.username,
    required this.email,

    this.partyUuid,
    this.role = 'employee',
    this.status = 'active',

    required this.tenantId,
    this.rawSyncStatus = 'pending',
    this.rawSyncAction = 'none',
    this.syncUuid,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  @override
  SyncStatus get parsedSyncStatus => SyncStatus.fromString(rawSyncStatus);
  @override
  SyncAction get parsedSyncAction => SyncAction.fromString(rawSyncAction);
  @override
  bool get hasConflict => false;
  @override
  bool get isActive => deletedAt == null;
  @override
  bool get isPendingCreate =>
      parsedSyncStatus == SyncStatus.pending &&
      parsedSyncAction == SyncAction.insert;
  @override
  bool get isPendingDelete =>
      parsedSyncStatus == SyncStatus.pending &&
      parsedSyncAction == SyncAction.delete;
  @override
  bool get needsPush =>
      isPendingCreate ||
      isPendingDelete ||
      parsedSyncStatus == SyncStatus.pending;
}
