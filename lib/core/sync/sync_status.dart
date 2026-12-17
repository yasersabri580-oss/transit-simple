/// Represents the synchronisation state of a locally-stored entity.
///
/// ## State transitions
///
/// ```
/// [pending] ──(push success)──► [synced]
/// [pending] ──(conflict)──────► [conflict]
/// [synced]  ──(local edit)────► [pending]
/// [conflict]──(user resolves)──► [pending]
/// ```
///
/// Rules:
/// - A record starts as [pending] when first created locally.
/// - It becomes [synced] once the server acknowledges the push.
/// - If the server returns a newer version during pull, and a local pending
///   change also exists, the record becomes [conflict].
/// - [deleted] is an intermediate state for a soft-deleted record that has
///   not yet been acknowledged by the server.
/// - [failed] means the push has exceeded its retry budget; manual
///   intervention is required.
enum SyncStatus {
  /// The record has a local change (create/update/delete) that has not yet
  /// been pushed to the server.
  pending,

  /// The record is consistent with the server — no outstanding local changes.
  synced,

  /// Both a local change and a newer server version exist simultaneously.
  /// The user must resolve this manually.
  conflict,

  /// The record has been soft-deleted locally but the server delete has not
  /// yet been acknowledged.
  deleted,

  /// The push has permanently failed (retry budget exhausted).
  failed;

  /// Converts a raw string (e.g., stored in the database) to a [SyncStatus].
  ///
  /// Falls back to [pending] for unrecognised values so that the app can
  /// always make forward progress.
  static SyncStatus fromString(String? raw) => switch (raw) {
    'synced' => synced,
    'conflict' => conflict,
    'deleted' => deleted,
    'failed' => failed,
    _ => pending,
  };

  /// The canonical string representation stored in the database.
  String get value => name;
}

/// Legacy alias kept for backwards compatibility with the sync-queue table.
///
/// Prefer [SyncStatus] for all new code.
enum SyncQueueStatus { pending, synced, failed, conflict }
