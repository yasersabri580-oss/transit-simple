import 'package:transit/core/database/app_database.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:transit/core/sync/sync_manager.dart';
import 'package:transit/core/sync/initial_sync_scheduler.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/modules/auth/data/datasource/auth_local_data_source.dart';
import 'package:transit/modules/auth/data/model/auth_response_model.dart';
import 'package:transit/modules/auth/data/model/auth_user_model.dart';

/// One stream for the active login. PostgreSQL revisions recover missed events;
/// there is no periodic authorization HTTP request.
class AuthorizationRefreshService with WidgetsBindingObserver {
  AuthorizationRefreshService(this.auth, this.local, this.client) {
    auth.addListener(_identityChanged);
    WidgetsBinding.instance.addObserver(this);
    _reservationInterceptor = InterceptorsWrapper(
      onResponse: (response, handler) {
        if (response.requestOptions.method != 'GET' &&
            !response.requestOptions.path.startsWith('/auth/')) {
          unawaited(replenishOfflineAuthorizations());
        }
        handler.next(response);
      },
    );
    client.dio.interceptors.add(_reservationInterceptor);
    _identityChanged();
  }
  final TenantManager auth;
  final AuthLocalDataSource local;
  final DioClient client;
  String? _lastToken;
  CancelToken? _connection;
  Timer? _retry;
  Timer? _expiry;
  Future<void>? _flight;
  bool _disposed = false;
  bool _paused = false;
  int _attempt = 0;
  int _wantedRevision = 0;
  int _generation = 0;
  late final Interceptor _reservationInterceptor;
  Future<void>? _reservationFlight;

  /// Refill on commits/reconnect, only when the local reserve is low. Existing
  /// claimed operation UUIDs and their approval evidence are never overwritten.
  Future<void> replenishOfflineAuthorizations({bool force = false}) {
    if (_reservationFlight != null) return _reservationFlight!;
    return _reservationFlight = _replenish(force).whenComplete(() {
      _reservationFlight = null;
    });
  }

  Future<void> _replenish(bool force) async {
    final token = auth.token;
    bool current() =>
        !_disposed &&
        !auth.replacingBranchSession &&
        auth.hasValidSession &&
        auth.token == token;
    if (!current()) return;
    try {
      final available = await local.db
          .customSelect(
            'SELECT count(*) AS n FROM offline_authorization_leases WHERE tenant_id=? AND user_uuid=? AND branch_uuid=? AND revision=? AND claimed_uuid IS NULL AND expires_at>?',
            variables: [
              Variable(auth.tenant!.id),
              Variable(auth.currentUser!.syncUuid),
              Variable(auth.branch!.syncUuid),
              Variable(auth.authorizationRevision),
              Variable(DateTime.now().toUtc().toIso8601String()),
            ],
          )
          .getSingle();
      if (!force && available.read<int>('n') >= 4) return;
      final response = await client.dio.post('/auth/offline-authorizations');
      if (!current()) return;
      final tenant = auth.tenant!.id,
          user = auth.currentUser!.syncUuid,
          branch = auth.branch!.syncUuid;
      await local.db.transaction(() async {
        if (!current()) throw StateError('identity_changed');
        for (final lease in (response.data as Map)['data'] as List) {
          await local.db.customStatement(
            'INSERT OR IGNORE INTO offline_authorization_leases(operation_uuid,tenant_id,user_uuid,branch_uuid,revision,permissions,expires_at) VALUES(?,?,?,?,?,?,?)',
            [
              lease['operation_uuid'],
              tenant,
              user,
              branch,
              lease['authorization_revision'],
              jsonEncode(lease['permission_names']),
              lease['expires_at'],
            ],
          );
        }
        if (!current()) throw StateError('identity_changed');
      });
    } catch (_) {
      /* Offline drafts and their existing reservations are retained. */
    }
  }

  void _identityChanged() {
    if (_lastToken == auth.token) return;
    _lastToken = auth.token;
    _generation++;
    _connection?.cancel();
    _connection = null;
    _retry?.cancel();
    _expiry?.cancel();
    _wantedRevision = 0;
    _attempt = 0;
    if (auth.hasValidSession) {
      final token = auth.token!;
      _expiry = Timer(
        auth.session!.expiresAt.difference(DateTime.now()),
        () => unawaited(client.authInterceptor.expireSession(token)),
      );
      if (!_paused) unawaited(_connect(_generation));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _paused = false;
      _retry?.cancel();
      if (auth.hasValidSession && _connection == null) {
        unawaited(_connect(_generation));
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _paused = true;
      _retry?.cancel();
      _connection?.cancel();
    }
  }

  bool _current(int generation) =>
      !_disposed &&
      !_paused &&
      generation == _generation &&
      auth.hasValidSession;

  Future<void> _connect(int generation) async {
    if (!_current(generation) || _connection != null) return;
    final connection = CancelToken();
    _connection = connection;
    final token = auth.token!;
    try {
      final response = await client.dio.get<ResponseBody>(
        '/auth/access-events',
        cancelToken: connection,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: Duration.zero,
          followRedirects: false,
          headers: {
            'Accept': 'text/event-stream',
            'Last-Event-ID': '${auth.authorizationRevision}',
          },
        ),
      );
      if (response.headers
              .value('content-type')
              ?.startsWith('text/event-stream') !=
          true) {
        throw const FormatException('Invalid event stream');
      }
      String event = '';
      final data = <String>[];
      await for (final line
          in response.data!.stream
              .cast<List<int>>()
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .timeout(const Duration(seconds: 45))) {
        if (!_current(generation)) break;
        if (line.startsWith(':')) {
          _attempt = 0;
          continue;
        }
        if (line.startsWith('event:')) {
          event = line.substring(6).trim();
        }
        if (line.startsWith('data:')) {
          data.add(line.substring(5).trimLeft());
        }
        if (line.isEmpty && data.isNotEmpty) {
          final payload = jsonDecode(data.join('\n')) as Map;
          data.clear();
          if (event == 'session.revoked' || event == 'session.expired') {
            await client.authInterceptor.expireSession(token);
            break;
          }
          if (event == 'access.changed') {
            if (payload['tenant_id'] != auth.tenant?.id ||
                payload['user_uuid'] != auth.currentUser?.syncUuid) {
              throw const FormatException('Event scope mismatch');
            }
            final revision = (payload['authorization_revision'] as num).toInt();
            _wantedRevision = max(_wantedRevision, revision);
            if (revision > auth.authorizationRevision) await refresh();
            _attempt = 0;
            await replenishOfflineAuthorizations();
          }
        }
      }
    } catch (_) {
      // The interceptor owns 401 handling. Transport failures reconnect with a
      // bounded backoff, including heartbeat timeout and snapshot failures.
    } finally {
      connection.cancel();
      if (identical(_connection, connection)) _connection = null;
      if (_current(generation)) {
        final seconds = min(30, 1 << min(_attempt++, 5));
        _retry = Timer(
          Duration(milliseconds: seconds * 1000 + Random().nextInt(250)),
          () => unawaited(_connect(generation)),
        );
      }
    }
  }

  Future<void> refreshAfterMutation() async {
    final previous = _flight;
    if (previous != null) await previous;
    await refresh();
  }

  Future<void> refresh() {
    if (_flight != null) return _flight!;
    return _flight = _refresh().whenComplete(() {
      _flight = null;
    });
  }

  Future<void> _refresh() async {
    final token = auth.token;
    bool current() =>
        !_disposed &&
        !auth.replacingBranchSession &&
        auth.hasValidSession &&
        auth.token == token;
    if (!current()) return;
    do {
      final response = await client.dio.get('/auth/access-snapshot');
      if (!current()) return;
      final data = Map<String, dynamic>.from(
        (response.data as Map)['data'] as Map,
      );
      if (data['tenant_id'] != auth.tenant?.id ||
          (data['user'] as Map)['sync_uuid'] != auth.currentUser?.syncUuid) {
        throw const FormatException('Snapshot scope mismatch');
      }
      final cached = await local.getAuth();
      if (cached == null || !current()) return;
      final snapshot = AuthResponseModel.fromMap({
        'user': {
          ...(data['user'] as Map),
          if ((data['user'] as Map)['branch_uuid'] == null)
            'branch_uuid': cached.membershipBranchUuid,
        },
        'access': data['access'],
        'tenant': {
          ...auth.tenant!.toMap(),
          if (data['branches'] != null) 'branches': data['branches'],
          if (data['has_additional_branches'] != null)
            'has_additional_branches': data['has_additional_branches'],
          'owner_user_uuid': data['owner_user_uuid'],
        },
        'session': auth.session!.toMap(),
      });
      if (snapshot.authorizationRevision < auth.authorizationRevision) return;
      await local.db.transaction(() async {
        if (!current()) throw StateError('identity_changed');
        await local.saveAuth(snapshot, expectedToken: token);
        // Full editor relations and user names arrive from the same database
        // snapshot. Drift watchers publish them together after the commit.
        for (final value in (data['users'] as List? ?? const [])) {
          final row = AuthUserModel.fromMap(
            Map<String, dynamic>.from(value as Map),
          );
          final map = Map<String, dynamic>.from(value);
          final companion = row.toCompanion().copyWith(
            deletedAt: Value(
              DateTime.tryParse(map['deleted_at']?.toString() ?? ''),
            ),
            updatedAt: Value(DateTime.parse(map['updated_at'].toString())),
          );
          final existing = await (local.db.select(
            local.db.users,
          )..where((u) => u.syncUuid.equals(row.syncUuid))).getSingleOrNull();
          if (existing != null &&
              (existing.syncStatus.name != 'synced' ||
                  existing.syncAction.name != 'none')) {
            await (local.db.update(
              local.db.users,
            )..where((u) => u.syncUuid.equals(row.syncUuid))).write(
              UsersCompanion(
                role: companion.role,
                status: companion.status,
                deletedAt: companion.deletedAt,
              ),
            );
          } else {
            await local.db
                .into(local.db.users)
                .insertOnConflictUpdate(companion);
          }
        }
        for (final relation in snapshot.accessibilityResponse.userRoles) {
          final row = relation;
          final parent =
              await (local.db.select(local.db.users)
                    ..where((u) => u.syncUuid.equals(row.userSyncUuid)))
                  .getSingleOrNull();
          if (parent == null) continue;
          await local.db
              .into(local.db.userRoles)
              .insertOnConflictUpdate(row.toDrift());
        }
        await local.db.customStatement(
          "UPDATE access_mutation_receipts SET state='refreshed' WHERE tenant_id=? AND revision<=?",
          [snapshot.tenant.id, snapshot.authorizationRevision],
        );
        if (!current()) throw StateError('identity_changed');
      });
      if (!current()) return;
      final previousPermissions = auth.permissions;
      await auth.applyAuth(snapshot);
      if (current() &&
          sl.isRegistered<InitialSyncScheduler>() &&
          (previousPermissions.length != auth.permissions.length ||
              !previousPermissions.containsAll(auth.permissions))) {
        // A new grant must download its module in this session. A revocation
        // must stop future reads of its module immediately.
        await sl<InitialSyncScheduler>().synchronize(refresh: true);
      }
      if (current() && sl.isRegistered<SyncManager>()) {
        await sl<SyncManager>().resumeAuthenticated();
      }
      if (current()) await _resumeReviewed(current);
    } while (current() && _wantedRevision > auth.authorizationRevision);
  }

  Future<void> _resumeReviewed(bool Function() current) async {
    final tenant = auth.tenant!.id, branch = auth.branch!.id;
    final branchUuid = auth.branch!.syncUuid, user = auth.currentUser!.syncUuid;
    final key = 'auth.queue-revision.$tenant.$branchUuid.$user';
    final revision = auth.authorizationRevision;
    final previous = (await local.db.getAppSetting(key))?.value;
    final changed = previous != '$revision';
    final sync = sl.isRegistered<SyncManager>() ? sl<SyncManager>() : null;
    var resume = false;
    bool regrantedPermissions(Object? raw) {
      if (raw is! String) return false;
      try {
        final values = jsonDecode(raw);
        return values is List &&
            values.isNotEmpty &&
            values.every((value) => value is String && auth.can(value));
      } catch (_) {
        return false;
      }
    }

    Future<bool> approved(Object? request) async {
      if (request is! String || !current()) return false;
      try {
        final response = await client.dio.get(
          '/pending-permission-operations/$request',
        );
        return current() &&
            (response.data as Map)['data']['status'] == 'approved';
      } catch (_) {
        return false;
      }
    }

    // Join server reservations: a retained queue of a different login must not
    // be sent under the newly authenticated user's identity.
    final queued = await local.db
        .customSelect(
          '''SELECT q.id,q.reason_code,q.approval_request_uuid,j.authorization_permissions FROM sync_queue q
      JOIN offline_authorization_leases l ON l.operation_uuid=q.operation_uuid
      LEFT JOIN sync_operation_journal j ON j.queue_id=q.id
      WHERE l.tenant_id=? AND l.user_uuid=? AND l.branch_uuid=?
      AND q.status IN ('pending_approval','authorization_blocked')''',
          variables: [Variable(tenant), Variable(user), Variable(branchUuid)],
        )
        .get();
    for (final row in queued) {
      final request = row.data['approval_request_uuid'];
      final regranted =
          changed &&
          request == null &&
          regrantedPermissions(row.data['authorization_permissions']) &&
          {
            'PERMISSION_DENIED',
            'PERMISSION_CHANGED',
          }.contains(row.data['reason_code']);
      if ((regranted || await approved(request)) && current() && sync != null) {
        await sync.resetItemForRetry(row.read<int>('id'));
        resume = true;
      }
    }
    final finance = await local.db
        .customSelect(
          '''SELECT f.* FROM finance_sync_outbox f
      JOIN offline_authorization_leases l ON l.operation_uuid=f.authorization_operation_uuid
      WHERE f.tenant_id=? AND f.branch_id IN (0,?) AND l.user_uuid=? AND l.branch_uuid=?
      AND f.authorization_state IN ('pending_approval','authorization_blocked')''',
          variables: [
            Variable(tenant),
            Variable(branch),
            Variable(user),
            Variable(branchUuid),
          ],
        )
        .get();
    for (final row in finance) {
      final request = row.data['approval_request_uuid'];
      final regranted =
          changed &&
          request == null &&
          regrantedPermissions(row.data['authorization_permissions']) &&
          {
            'PERMISSION_DENIED',
            'PERMISSION_CHANGED',
          }.contains(row.data['authorization_code']);
      if ((regranted || await approved(request)) && current()) {
        await local.db.customStatement(
          "UPDATE finance_sync_outbox SET authorization_state='pending',authorization_code=NULL WHERE tenant_id=? AND branch_id=? AND entity_type=? AND entity_uuid=?",
          [
            tenant,
            row.data['branch_id'],
            row.data['entity_type'],
            row.data['entity_uuid'],
          ],
        );
        resume = true;
      }
    }
    final freight = await local.db
        .customSelect(
          "SELECT * FROM freight_sync_checkpoints WHERE tenant_id=? AND branch_uuid=? AND authorization_user_uuid=? AND authorization_state IN ('pending_approval','authorization_blocked')",
          variables: [Variable(tenant), Variable(branchUuid), Variable(user)],
        )
        .get();
    for (final row in freight) {
      final request = row.data['approval_request_uuid'];
      final regranted =
          changed &&
          request == null &&
          regrantedPermissions(row.data['authorization_permissions']) &&
          {
            'PERMISSION_DENIED',
            'PERMISSION_CHANGED',
          }.contains(row.data['code']);
      if ((regranted || await approved(request)) && current()) {
        await local.db.customStatement(
          "UPDATE freight_sync_checkpoints SET authorization_state='pending',code='queued' WHERE service=? AND collection=? AND uuid=?",
          [row.data['service'], row.data['collection'], row.data['uuid']],
        );
        resume = true;
      }
    }
    if (!current()) return;
    await local.db.upsertAppSetting(key: key, value: '$revision');
    if (resume) sync?.scheduleSync();
  }

  void dispose() {
    _disposed = true;
    client.dio.interceptors.remove(_reservationInterceptor);
    _connection?.cancel();
    _retry?.cancel();
    _expiry?.cancel();
    auth.removeListener(_identityChanged);
    WidgetsBinding.instance.removeObserver(this);
  }
}
