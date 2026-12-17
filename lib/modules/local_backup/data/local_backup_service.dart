import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';
import 'backup_container.dart';
import 'sqlite_snapshot.dart';

/// Host supplies the real database path and authenticated scope.
abstract interface class BackupContext {
  (int, String, String)? get authorizedIdentity;
  Future<String> databasePath();
  int get schemaVersion;
}

class BackupDestination {
  const BackupDestination(this.uri, this.label);
  final String uri, label;
  factory BackupDestination.fromMap(Map value) =>
      BackupDestination(value['uri'] as String, value['label'] as String);
}

class SavedBackup {
  const SavedBackup(this.uri, this.filename, this.size, this.destination);
  final String uri, filename, destination;
  final int size;
}

abstract interface class BackupStorage {
  Future<BackupDestination?> destination();
  Future<BackupDestination?> chooseDestination();
  Future<SavedBackup> save(String filename, Uint8List bytes);
  Future<void> locate();
}

class AndroidBackupStorage implements BackupStorage {
  static const _channel = MethodChannel('com.transit.simple/local_backup');
  Future<T?> _call<T>(String method, [Map<String, Object>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      throw BackupFailure(e.code);
    } on MissingPluginException {
      throw const BackupFailure('platform');
    }
  }

  @override
  Future<BackupDestination?> destination() async {
    final map = await _call<Map>('destination');
    return map == null ? null : BackupDestination.fromMap(map);
  }

  @override
  Future<BackupDestination?> chooseDestination() async {
    final map = await _call<Map>('chooseDestination');
    return map == null ? null : BackupDestination.fromMap(map);
  }

  @override
  Future<SavedBackup> save(String filename, Uint8List bytes) async {
    final map = (await _call<Map>('save', {
      'filename': filename,
      'bytes': bytes,
    }))!;
    return SavedBackup(
      map['uri'] as String,
      map['filename'] as String,
      map['size'] as int,
      map['destination'] as String,
    );
  }

  @override
  Future<void> locate() async {
    await _call<void>('locate');
  }
}

/// One local exporter shared by all Settings pages. No sync or HTTP dependency.
class LocalBackupService {
  LocalBackupService(
    this.context, {
    BackupStorage? storage,
    Future<String> Function()? appVersion,
  }) : storage = storage ?? AndroidBackupStorage(),
       _appVersion = appVersion ?? _version;
  final BackupContext context;
  final BackupStorage storage;
  final Future<String> Function() _appVersion;
  bool _running = false;
  static Future<String> _version() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  }

  void _authorize() {
    // A whole device database is broader than a row-level report. Export only
    // for its authenticated owner, never by weakening the server's RBAC.
    if (context.authorizedIdentity == null) throw const BackupFailure('permission');
  }

  Future<SavedBackup?> create({
    String? password,
    void Function(String)? onStage,
  }) async {
    if (_running) throw const BackupFailure('busy');
    _running = true;
    try {
      _authorize();
      final identity = context.authorizedIdentity!;
      onStage?.call('destination');
      final destination =
          await storage.destination() ?? await storage.chooseDestination();
      if (destination == null) return null;
      // Get the actual persistent path from the established Drift connection.
      final path = await context.databasePath();
      if (path.isEmpty) throw const BackupFailure('database');
      onStage?.call('snapshot');
      final bytes = await buildLocalBackup(
        databasePath: path,
        tenantId: identity.$1,
        schemaVersion: context.schemaVersion,
        appVersion: await _appVersion(),
        password: password,
      );
      _authorize();
      if (identity != context.authorizedIdentity) {
        throw const BackupFailure('permission');
      }
      onStage?.call('saving');
      final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
        RegExp('[^0-9TZ]'),
        '',
      );
      return await storage.save(
        'transit-simple-$stamp-${const Uuid().v4()}.transitsimplebackup',
        bytes,
      );
    } on BackupFailure {
      rethrow;
    } catch (_) {
      throw const BackupFailure('failed');
    } finally {
      _running = false;
    }
  }
}
