import 'package:dio/dio.dart' show DioException;
import 'dart:convert';
import 'package:transit/core/database/access_commit_store.dart';
import 'package:drift/drift.dart';
import 'package:transit/core/constants/handlers.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/database/tables/users_table.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:transit/core/result/result.dart';
import 'package:transit/core/sync/conflict_resolver.dart';
import 'package:transit/core/sync/sync_action.dart';
import 'package:transit/core/sync/sync_manager.dart';
import 'package:transit/core/sync/sync_policy.dart';
import 'package:transit/core/sync/sync_status.dart';
import 'package:transit/modules/users/accessibility/data/datasource/accessbility_local_datasource.dart';
import 'package:transit/modules/users/data/datasource/user_remote_data_source.dart';
import 'package:transit/modules/users/data/model/user_model.dart';

abstract class UserLocalDataSource {
  Future<List<UserModel>> getUsers({int? tenantId});
  Stream<List<UserModel>> watchUsers({int? tenantId});
  Future<UserModel> createUser({
    required String name,
    required String username,
    required String email,
    required String password,
    String? partyUuid,
    String role,
    String status,
    required int tenantId,
    required String syncUuid,
    required String syncStatus,
  });
  Future<UserModel> updateUser({
    required String syncUuid,
    required String name,
    required String username,
    required String email,
    String? password,
    String? partyUuid,
    bool updatePartyLink = false,
    String role,
    String status,
  });
  Future<void> deleteUser(String syncUuid);
  Future<void> upsertFromRemote(UserModel model, {SyncAction? operation});
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  final AppDatabase db;
  final SyncManager syncManager;
  final UserRemoteDataSource remoteDataSource;
  final AccessiblityLocalDataSource accessiblityLocalDataSource;
  final Future<void> Function()? refreshAuthorization;
  final _cr = const ConflictResolver();

  UserLocalDataSourceImpl({
    required this.db,
    required this.syncManager,
    required this.remoteDataSource,
    required this.accessiblityLocalDataSource,
    this.refreshAuthorization,
  }) {
    syncManager.registerHandler(Handlers.users.name, _handleSync);

    syncManager.registerReEnqueue(Handlers.users.name, (uuid) async {
      final row = await (db.select(
        db.users,
      )..where((t) => t.syncUuid.equals(uuid))).getSingleOrNull();
      if (row == null || row.syncStatus == SyncStatus.synced) return;
      await syncManager.enqueue(
        entityType: Handlers.users.name,
        entityLocalId: uuid,
        operation: row.syncAction.name,
        payload: json.encode({
          'sync_uuid': row.syncUuid,
          'name': row.name,
          'party_uuid': row.partyUuid,
          'username': row.username,
          'email': row.email,
          'role': row.role,
          'status': row.status.name,
          'sync_status': row.syncStatus.name,
        }),
      );
    });

    syncManager.registerServerChecker(Handlers.users.name, (uuid) async {
      final response = await remoteDataSource.getUser(uuid);
      if (response.response.statusCode == 200) return true;
      if (response.response.statusCode == 404) return false;

      return null; // network / server error
    });
  }

  UserModel _fromRow(AppUser row) => UserModel(
    id: row.id,
    name: row.name,
    partyUuid: row.partyUuid,
    username: row.username ?? "",
    email: row.email ?? "",

    role: row.role,
    status: row.status.name,

    tenantId: row.tenantId ?? 0,
    rawSyncStatus: row.syncStatus.name,
    rawSyncAction: row.syncAction.name,
    syncUuid: row.syncUuid,
    createdAt: row.createdAt.toIso8601String(),
    updatedAt: row.updatedAt.toIso8601String(),
    deletedAt: row.deletedAt?.toIso8601String(),
  );

  @override
  Future<List<UserModel>> getUsers({int? tenantId}) async {
    final q = db.select(db.users)..where((u) => u.deletedAt.isNull());
    if (tenantId != null) q.where((u) => u.tenantId.equals(tenantId));
    return (await q.get()).map(_fromRow).toList();
  }

  @override
  Stream<List<UserModel>> watchUsers({int? tenantId}) {
    final q = db.select(db.users)..where((u) => u.deletedAt.isNull());
    if (tenantId != null) q.where((u) => u.tenantId.equals(tenantId));
    return q.watch().map((rows) => rows.map(_fromRow).toList());
  }

  @override
  Future<UserModel> createUser({
    required String name,
    required String username,
    required String email,
    required String password,
    String? partyUuid,
    String role = 'employee',
    String status = 'active',
    required int tenantId,
    required String syncUuid,
    String syncStatus = 'pending',
  }) async {
    await _validatePartyLink(tenantId, partyUuid);
    // Server acknowledgement precedes local persistence: no offline credential queue.
    await refreshAuthorization?.call();
    final result = await remoteDataSource.createUser({
      'name': name,
      'username': username,
      'email': email,
      'password': password,
      'party_uuid': partyUuid,
      'role': role,
      'status': status,
      'tenant_id': tenantId,
    }, syncUuid);
    final user = result.data;
    if (result.e != null ||
        ![200, 201].contains(result.response.statusCode) ||
        user == null ||
        user.id <= 0 ||
        user.tenantId != tenantId ||
        user.syncUuid != syncUuid) {
      throw StateError('user_creation_not_acknowledged');
    }
    await AccessCommitStore.settle(
      db,
      tenantId,
      'users',
      syncUuid,
      () => upsertFromRemote(user, operation: SyncAction.none),
      refreshAuthorization,
    );
    return user;
  }

  @override
  Future<UserModel> updateUser({
    required String syncUuid,
    required String name,
    required String username,
    required String email,
    String? password,
    String? partyUuid,
    bool updatePartyLink = false,
    String role = 'employee',
    String status = 'active',
  }) async {
    final ex = await (db.select(
      db.users,
    )..where((u) => u.syncUuid.equals(syncUuid))).getSingle();
    if (updatePartyLink) await _validatePartyLink(ex.tenantId ?? 0, partyUuid);
    {
      // Credential changes are online too; never store a reset password in the outbox.
      await refreshAuthorization?.call();
      final result = await remoteDataSource.updateUser(syncUuid, {
        'sync_uuid': syncUuid,
        'name': name,
        'username': username,
        'email': email,
        'role': role,
        'status': status,
        if (password != null && password.isNotEmpty) 'password': password,
        if (updatePartyLink) 'party_uuid': partyUuid,
      });
      final user = result.data;
      if (result.e != null ||
          result.response.statusCode != 200 ||
          user == null ||
          user.syncUuid != syncUuid ||
          user.tenantId != ex.tenantId) {
        throw StateError('user_update_not_acknowledged');
      }
      await AccessCommitStore.settle(
        db,
        ex.tenantId ?? user.tenantId,
        'users',
        syncUuid,
        () async {
          final current = await (db.select(
            db.users,
          )..where((u) => u.syncUuid.equals(syncUuid))).getSingle();
          final committedAt = DateTime.tryParse(user.updatedAt ?? '');
          // SSE may publish this commit (or a later one) before the HTTP ACK.
          // Timestamp inequality is not a failed mutation. Keep a newer server
          // row or a newer local draft and retain its separate queue command.
          if (current.updatedAt != ex.updatedAt &&
              (current.syncAction != SyncAction.none ||
                  (committedAt != null &&
                      current.updatedAt.isAfter(committedAt)))) {
            return;
          }
          await upsertFromRemote(user, operation: SyncAction.none);
        },
        refreshAuthorization,
      );
      return user;
    }
  }

  @override
  Future<void> deleteUser(String syncUuid) async {
    {
      final existing = await (db.select(
        db.users,
      )..where((u) => u.syncUuid.equals(syncUuid))).getSingle();
      await refreshAuthorization?.call();
      final result = await remoteDataSource.deleteUser(syncUuid);
      if (result.e != null ||
          ![200, 204].contains(result.response.statusCode)) {
        throw StateError('user_delete_not_acknowledged');
      }
      await AccessCommitStore.settle(
        db,
        existing.tenantId!,
        'users',
        syncUuid,
        () async {
          await (db.update(
            db.users,
          )..where((u) => u.syncUuid.equals(syncUuid))).write(
            UsersCompanion(
              status: const Value(UserStatus.inactive),
              deletedAt: Value(DateTime.now().toUtc()),
              syncStatus: const Value(SyncStatus.synced),
              syncAction: const Value(SyncAction.none),
            ),
          );
        },
        refreshAuthorization,
      );
      return;
    }
    // User-role links own their sync lifecycle. Remove and enqueue them
    // before deleting the parent user so the FK cascade cannot hide them.
  }

  @override
  Future<void> upsertFromRemote(
    UserModel model, {
    SyncAction? operation,
  }) async {
    final pushResult = SyncPolicy.onPushSuccess();

    AppUser? ex;
    if (model.syncUuid != null) {
      ex = await (db.select(
        db.users,
      )..where((u) => u.syncUuid.equals(model.syncUuid!))).getSingleOrNull();
    }

    if (ex == null) {
      await db
          .into(db.users)
          .insert(
            UsersCompanion(
              id: Value(model.id),
              name: Value(model.name),
              partyUuid: Value(model.partyUuid),
              username: Value(model.username),
              email: Value(model.email),

              role: Value(model.role),
              status: Value(UserStatus.values.byName(model.status)),
              tenantId: Value(model.tenantId),
              syncUuid: Value(model.syncUuid ?? ""),
              syncStatus: Value(pushResult.status),
              syncAction: Value(pushResult.action),
              createdAt: Value(
                DateTime.tryParse(model.createdAt ?? "") ??
                    DateTime.now().toUtc(),
              ),
              updatedAt: Value(
                DateTime.tryParse(model.updatedAt ?? "") ??
                    DateTime.now().toUtc(),
              ),
              deletedAt: Value(DateTime.tryParse(model.deletedAt ?? "")),
            ),
            mode: InsertMode.insert,
          );
      return;
    }

    final res = operation == SyncAction.none
        ? ConflictResolution.overwriteLocal
        : _cr.resolve(
            localAction: ex.syncAction,
            localStatus: ex.syncStatus,
            localUpdatedAt: ex.updatedAt.toIso8601String(),
            serverUpdatedAt: model.updatedAt,
          );

    switch (res) {
      case ConflictResolution.overwriteLocal:
        await (db.update(db.users)..where((u) => u.id.equals(ex!.id))).write(
          UsersCompanion(
            name: Value(model.name),
            partyUuid: Value(model.partyUuid),
            username: Value(model.username),
            email: Value(model.email),
            role: Value(model.role),
            status: Value(UserStatus.values.byName(model.status)),
            syncUuid: Value(model.syncUuid ?? ex.syncUuid),
            syncStatus: Value(pushResult.status),
            syncAction: Value(pushResult.action),
            updatedAt: Value(
              DateTime.tryParse(model.updatedAt ?? "") ??
                  DateTime.now().toUtc(),
            ),
            deletedAt: Value(DateTime.tryParse(model.deletedAt ?? "")),
          ),
        );
        if (model.deletedAt != null) {
          await (db.delete(db.syncQueue)
                ..where((q) => q.entityLocalId.equals(model.syncUuid ?? ""))
                ..where((tbl) => tbl.entityType.equals(Handlers.users.name)))
              .go();
        }
      case ConflictResolution.markAsConflict:
        await (db.update(db.users)..where((u) => u.id.equals(ex!.id))).write(
          const UsersCompanion(syncStatus: Value(SyncStatus.failed)),
        );
        AppLogger.warning(
          'UserLocalDataSource: conflict for uuid=${ex.syncUuid}',
        );
      case ConflictResolution.keepLocal:
        AppLogger.info(
          'UserLocalDataSource: local is newer for uuid=${ex.syncUuid}',
        );
        break;
    }
  }

  Future<void> _validatePartyLink(int tenantId, String? uuid) async {
    if (uuid == null) return;
    final party =
        await (db.select(db.parties)..where(
              (p) => p.syncUuid.equals(uuid) & p.tenantId.equals(tenantId),
            ))
            .getSingleOrNull();
    if (party == null || party.deletedAt != null || !party.isActive) {
      throw StateError('linked_party_invalid');
    }
    if (party.serverVersion <= 0 || party.syncAction == 'insert') {
      throw StateError('linked_party_pending');
    }
  }

  Future<void> _handleSync(SyncQueueData item, SyncManager manager) async {
    // check if item exits in our entities before any sync

    final user = await (db.select(
      db.users,
    )..where((u) => u.syncUuid.equals(item.entityLocalId))).getSingleOrNull();

    if (user == null) {
      await manager.markSynced(item.id, item.entityLocalId);
      return;
    }
    ApiResult? response;
    await db.transaction(() async {
      try {
        final pr = SyncPolicy.onPushSuccess();

        switch (SyncAction.values.byName(item.operation)) {
          case SyncAction.insert:
            final p = json.decode(item.payload) as Map<String, dynamic>;
            response = await remoteDataSource.createUser(p, item.entityLocalId);
            await (db.update(
              db.users,
            )..where((u) => u.syncUuid.equals(item.entityLocalId))).write(
              UsersCompanion(
                syncUuid: Value(response?.data?.syncUuid ?? item.entityLocalId),
                syncStatus: Value(pr.status),
                syncAction: Value(pr.action),
              ),
            );
            //  await manager.markSynced(item.id, c.syncUuid ?? item.entityLocalId);
            break;

          case SyncAction.update:
            final p = json.decode(item.payload) as Map<String, dynamic>;

            response = await remoteDataSource.updateUser(
              p['sync_uuid'] as String,
              p,
            );
            await (db.update(
              db.users,
            )..where((u) => u.syncUuid.equals(item.entityLocalId))).write(
              UsersCompanion(
                syncStatus: Value(pr.status),
                syncAction: Value(pr.action),
                partyUuid: Value((response?.data as UserModel?)?.partyUuid),
                updatedAt: Value(
                  DateTime.tryParse(
                        (response?.data as UserModel?)?.updatedAt ?? '',
                      ) ??
                      user.updatedAt,
                ),
              ),
            );
            //  await manager.markSynced(item.id, u2.syncUuid ?? item.entityLocalId);
            break;

          case SyncAction.delete:
            final p = json.decode(item.payload) as Map<String, dynamic>;
            response = await remoteDataSource.deleteUser(
              p['sync_uuid'] as String,
            );
            await (db.update(
              db.users,
            )..where((u) => u.syncUuid.equals(item.entityLocalId))).write(
              UsersCompanion(
                syncStatus: Value(pr.status),
                syncAction: Value(pr.action),
              ),
            );

            break;

          case SyncAction.none:
            break;
        }
      } catch (e, st) {
        AppLogger.error(
          'UserLocalDataSource: sync failed',
          error: e,
          stackTrace: st,
        );
        if (e is DioException && e.response != null) {
          response = ApiResult(data: null, response: e.response!);
        }
      }
      await manager.processResponse(item: item, response: response?.response);
    });
  }
}
