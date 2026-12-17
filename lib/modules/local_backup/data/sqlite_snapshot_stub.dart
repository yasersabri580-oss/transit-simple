import 'dart:typed_data';
import 'backup_container.dart';

Future<Uint8List> buildLocalBackup({
  required String databasePath,
  required int tenantId,
  required int schemaVersion,
  required String appVersion,
  String? password,
}) async => throw const BackupFailure('platform');
