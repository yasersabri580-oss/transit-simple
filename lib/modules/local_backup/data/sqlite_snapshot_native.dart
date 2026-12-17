import 'dart:isolate';
import 'dart:typed_data';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';
import 'backup_container.dart';

/// Runs SQLite + KDF off the UI isolate. No network or production database
/// client is imported. Only the local path discovered from PRAGMA database_list.
Future<Uint8List> buildLocalBackup({
  required String databasePath,
  required int tenantId,
  required int schemaVersion,
  required String appVersion,
  String? password,
}) => Isolate.run(() async {
  final memory = InMemoryFileSystem(
    name: 'transity-backup-${const Uuid().v4()}',
  );
  sqlite3.registerVirtualFileSystem(memory);
  Database? source, snapshot;
  try {
    source = sqlite3.open(databasePath, mode: OpenMode.readOnly);
    source.execute('PRAGMA busy_timeout=2000');
    source.execute('BEGIN');
    // Establish one read snapshot, pinning its WAL end mark. A competing
    // writer may commit; uncommitted changes can never enter this snapshot.
    final version = source.select('PRAGMA user_version').single.values.single;
    if (version != schemaVersion) throw const BackupFailure('schema');
    final tenants = source.select('SELECT id FROM tenants');
    if (tenants.length != 1 || tenants.single['id'] != tenantId) {
      throw const BackupFailure('scope');
    }
    final pages =
        source.select('PRAGMA page_count').single.values.single as int;
    final pageSize =
        source.select('PRAGMA page_size').single.values.single as int;
    if (pages * pageSize > BackupContainer.maxDatabaseBytes) {
      throw const BackupFailure('too_large');
    }
    snapshot = sqlite3.open(':memory:', uri: true);
    // SQLite online backup copies committed WAL pages through the engine.
    // One step with a pinned read transaction avoids restart/starvation.
    await source.backup(snapshot, nPage: -1).drain<void>();
    source.execute('ROLLBACK');
    source.close();
    source = null;
    snapshot.execute('PRAGMA journal_mode=MEMORY');
    snapshot.execute('PRAGMA temp_store=MEMORY');
    snapshot.execute('PRAGMA secure_delete=ON');
    // Business tables and schema remain intact. Session/settings/outbox
    // caches can contain legacy credentials or signed capabilities.
    const excluded = [
      'auth_sessions',
      'offline_authorization_leases',
      'sync_queue',
      'sync_operation_journal',
      'access_mutation_receipts',
      'access_change_receipts',
      'shipment_sync_attempt_history',
    ];
    final present = snapshot
        .select("SELECT name FROM sqlite_master WHERE type='table'")
        .map((r) => r['name'] as String)
        .toSet();
    for (final table in excluded) {
      if (present.contains(table)) snapshot.execute('DELETE FROM "$table"');
    }
    // Some app_settings rows are immutable business metadata used by freight
    // and finance triggers. Retain only their known non-secret namespaces.
    snapshot.execute("""DELETE FROM app_settings WHERE NOT (
      key LIKE 'freight.managedTrip.%' OR key LIKE 'finance.posted_at.%'
      OR key LIKE 'waybill.%' OR key LIKE 'receipt.display.%')""");
    // VACUUM removes free-page remnants (including earlier tokens). Its VFS
    // and temp store are memory-only, even for encrypted exports/crashes.
    snapshot.execute('VACUUM');
    final integrity = snapshot.select('PRAGMA integrity_check');
    if (integrity.length != 1 ||
        integrity.single.values.single != 'ok' ||
        snapshot.select('PRAGMA foreign_key_check').isNotEmpty) {
      throw const BackupFailure('integrity');
    }
    // VACUUM produces a portable DELETE-journal SQLite file through the
    // memory VFS. Backing up WAL directly into a version-1 VFS would require
    // unsupported shared-memory/WAL file operations.
    snapshot.execute("VACUUM INTO 'file:/snapshot.sqlite?vfs=${memory.name}'");
    snapshot.close();
    snapshot = null;
    final sqlite = Uint8List.fromList(memory.fileData['/snapshot.sqlite']!);
    return await BackupContainer.encode(
      sqlite: sqlite,
      schemaVersion: schemaVersion,
      appVersion: appVersion,
      createdAt: DateTime.now().toUtc(),
      excludedTables: excluded,
      password: password,
    );
  } on BackupFailure {
    rethrow;
  } on SqliteException catch (e) {
    throw BackupFailure(switch (e.resultCode) {
      5 || 6 => 'busy',
      13 => 'space',
      _ => 'integrity',
    });
  } catch (_) {
    throw const BackupFailure('failed');
  } finally {
    source?.close();
    snapshot?.close();
    // Best effort overwrite of owned buffers. Dart/OS cannot promise secure
    // erasure of every GC copy; no plaintext has been written to disk.
    for (final bytes in memory.fileData.values) {
      if (bytes != null) bytes.fillRange(0, bytes.length, 0);
    }
    sqlite3.unregisterVirtualFileSystem(memory);
  }
});
