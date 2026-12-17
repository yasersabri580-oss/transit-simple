import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

class OfflineAuthorizationStore {
  const OfflineAuthorizationStore(this.db);
  final AppDatabase db;

  /// Claims only a reservation previously issued by Go for this authenticated
  /// user and company. Older queued operations retain their original UUID.
  Future<String> claim(
    String entity,
    String uuid,
    String action, {
    int? branchId,
    String? branchUuid,
  }) => db.transaction(() async {
    final session =
        await (db.select(db.authSessions)
              ..orderBy([(s) => OrderingTerm.desc(s.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    if (session == null) return const Uuid().v4();
    final user = await (db.select(
      db.users,
    )..where((u) => u.syncUuid.equals(session.userUuid))).getSingleOrNull();
    if (user?.tenantId == null) return const Uuid().v4();
    final branch =
        await (db.select(db.branches)..where(
              (b) =>
                  b.tenantId.equals(user!.tenantId!) &
                  (branchId != null
                      ? b.id.equals(branchId)
                      : branchUuid != null
                      ? b.syncUuid.equals(branchUuid)
                      : b.isMain.equals(true)) &
                  b.isActive.equals(true),
            ))
            .getSingleOrNull();
    if (branch == null) return const Uuid().v4();
    final rows = await db
        .customSelect(
          '''SELECT operation_uuid FROM offline_authorization_leases
      WHERE tenant_id=? AND user_uuid=? AND branch_uuid=? AND claimed_uuid IS NULL AND expires_at>?
      ORDER BY revision DESC,operation_uuid LIMIT 1''',
          variables: [
            Variable.withInt(user!.tenantId!),
            Variable.withString(session.userUuid),
            Variable.withString(branch.syncUuid),
            Variable.withString(DateTime.now().toUtc().toIso8601String()),
          ],
        )
        .get();
    if (rows.isEmpty) return const Uuid().v4();
    final operation = rows.single.read<String>('operation_uuid');
    await db.customStatement(
      'UPDATE offline_authorization_leases SET claimed_entity=?,claimed_uuid=?,claimed_action=? WHERE operation_uuid=? AND claimed_uuid IS NULL',
      [entity, uuid, action, operation],
    );
    return operation;
  });

  /// Called inside the domain transaction that creates immutable freight rows.
  Future<void> captureFreight(int tenant, String branch, String actor) async {
    for (final table in ['freight_assignments', 'freight_events']) {
      final rows = await db
          .customSelect(
            '''SELECT uuid FROM $table f WHERE tenant_id=? AND branch_uuid=? AND actor_uuid=?
        AND NOT EXISTS(SELECT 1 FROM offline_authorization_leases l WHERE l.tenant_id=f.tenant_id AND l.user_uuid=f.actor_uuid AND l.branch_uuid=f.branch_uuid AND l.claimed_entity='freight-sync' AND l.claimed_uuid=f.uuid)''',
            variables: [Variable(tenant), Variable(branch), Variable(actor)],
          )
          .get();
      for (final row in rows) {
        await claim('freight-sync', row.read<String>('uuid'), 'insert');
      }
    }
  }
}
