import 'package:drift/drift.dart';

Future<void> installAuthorizationSyncSchema(GeneratedDatabase db) async {
  final columns = await db.customSelect('PRAGMA table_info(sync_queue)').get();
  for (final name in [
    'operation_uuid',
    'reason_code',
    'approval_request_uuid',
  ]) {
    if (!columns.any((row) => row.data['name'] == name)) {
      await db.customStatement('ALTER TABLE sync_queue ADD COLUMN $name TEXT');
    }
  }
  await db.customStatement(
    '''CREATE TABLE IF NOT EXISTS offline_authorization_leases(
    operation_uuid TEXT PRIMARY KEY, tenant_id INTEGER NOT NULL,
    user_uuid TEXT NOT NULL, branch_uuid TEXT NOT NULL, revision INTEGER NOT NULL,
    permissions TEXT NOT NULL, expires_at TEXT NOT NULL, claimed_entity TEXT,
    claimed_uuid TEXT, claimed_action TEXT)''',
  );
  final finance = await db
      .customSelect('PRAGMA table_info(finance_sync_outbox)')
      .get();
  if (finance.isNotEmpty) {
    for (final column in [
      'authorization_operation_uuid TEXT',
      "authorization_state TEXT NOT NULL DEFAULT 'pending'",
      'authorization_code TEXT',
      'approval_request_uuid TEXT',
      'authorization_payload TEXT',
      'authorization_path TEXT',
      'authorization_method TEXT',
      "authorization_permissions TEXT NOT NULL DEFAULT '[]'",
    ]) {
      if (!finance.any((row) => row.data['name'] == column.split(' ').first)) {
        await db.customStatement(
          'ALTER TABLE finance_sync_outbox ADD COLUMN $column',
        );
      }
    }
  }
  final freight = await db
      .customSelect('PRAGMA table_info(freight_sync_checkpoints)')
      .get();
  if (freight.isNotEmpty) {
    for (final column in [
      'authorization_operation_uuid TEXT',
      "authorization_state TEXT NOT NULL DEFAULT 'pending'",
      'approval_request_uuid TEXT',
      'authorization_payload TEXT',
      'authorization_user_uuid TEXT',
      "authorization_permissions TEXT NOT NULL DEFAULT '[]'",
      "operation_state TEXT NOT NULL DEFAULT 'pending'",
    ]) {
      if (!freight.any((row) => row.data['name'] == column.split(' ').first)) {
        await db.customStatement(
          'ALTER TABLE freight_sync_checkpoints ADD COLUMN $column',
        );
      }
    }
  }
}
