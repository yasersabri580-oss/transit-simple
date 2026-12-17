// Re-export from sync_operation.dart to keep a consistent import path.
//
// New code should import 'package:transit/core/sync/sync_action.dart';
// The SyncAction enum lives in sync_operation.dart (renamed in-place) but is
// also accessible via this file for forward-compatibility.
export 'sync_operation.dart' show SyncAction;
