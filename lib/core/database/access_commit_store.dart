import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:uuid/uuid.dart';

/// Called only after a validated mutation ACK. Local reconciliation or a
/// subsequent read can fail without changing the outcome of that commit.
abstract final class AccessCommitStore {
  static Future<void> settle(
    AppDatabase db,
    int tenant,
    String type,
    String uuid,
    Future<void> Function() apply,
    Future<void> Function()? refresh,
  ) async {
    final receipt = const Uuid().v4();
    try {
      await db.transaction(() async {
        await db.customStatement(
          "INSERT INTO access_change_receipts(id,tenant_id,entity_type,sync_uuid,state) VALUES(?,?,?,?,'acknowledged')",
          [receipt, tenant, type, uuid],
        );
        try {
          // A savepoint preserves the receipt if applying the canonical row
          // fails. No partial local mutation can escape that savepoint.
          await db.transaction(apply);
        } catch (_) {
          AppLogger.warning(
            'access_commit_local_reconciliation_pending type=$type uuid=$uuid',
          );
        }
      });
    } catch (_) {
      AppLogger.warning(
        'access_commit_local_reconciliation_pending type=$type uuid=$uuid',
      );
    }
    if (refresh == null) return;
    try {
      await refresh();
      await db.customStatement(
        "UPDATE access_change_receipts SET state='reconciled' WHERE id=?",
        [receipt],
      );
    } catch (_) {
      AppLogger.warning(
        'access_committed_refresh_pending type=$type uuid=$uuid',
      );
    }
  }
}
