import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';

class BackupFailure implements Exception {
  const BackupFailure(this.code);
  final String code;
  @override
  String toString() => 'backup_$code';
}

/// Interoperable ZIP envelope. Decryption/extraction belongs to independent
/// inspection tools, never to an import path in the mobile application.
class BackupContainer {
  static const format = 'transit-simple-local-sqlite';
  static const version = 1;
  static const maxDatabaseBytes = 64 * 1024 * 1024;
  static const memoryKiB = 65536;
  static const iterations = 3;
  static const parallelism = 1;

  static Future<Uint8List> encode({
    required Uint8List sqlite,
    required int schemaVersion,
    required String appVersion,
    required DateTime createdAt,
    required List<String> excludedTables,
    String? password,
  }) async {
    if (sqlite.length > maxDatabaseBytes)
      throw const BackupFailure('too_large');
    if (password != null && password.runes.length < 12) {
      throw const BackupFailure('password');
    }
    final manifest = utf8.encode(
      jsonEncode({
        'format': format,
        'format_version': version,
        'app_version': appVersion,
        'schema_version': schemaVersion,
        'created_at': createdAt.toUtc().toIso8601String(),
        'scope':
            'local SQLite only; external attachments and online-only records excluded',
        'excluded_tables': excludedTables,
        'retained_setting_prefixes': [
          'freight.managedTrip.',
          'finance.posted_at.',
          'waybill.',
          'receipt.display.',
        ],
        'files': [
          {
            'name': 'snapshot.sqlite',
            'size': sqlite.length,
            'sha256': sha256.convert(sqlite).toString(),
          },
        ],
      }),
    );
    final inner = Archive()
      ..addFile(ArchiveFile('manifest.json', manifest.length, manifest))
      ..addFile(ArchiveFile('snapshot.sqlite', sqlite.length, sqlite));
    final payload = Uint8List.fromList(ZipEncoder().encode(inner));
    final header = <String, Object?>{
      'format': format,
      'format_version': version,
      'encrypted': password != null,
      'payload_sha256': sha256.convert(payload).toString(),
    };
    SecretKey? key;
    List<int>? nonce;
    if (password != null) {
      final random = Random.secure();
      final salt = List<int>.generate(16, (_) => random.nextInt(256));
      nonce = List<int>.generate(12, (_) => random.nextInt(256));
      header['encryption'] = {
        'cipher': 'AES-256-GCM',
        'tag_bytes': 16,
        'kdf': 'Argon2id',
        'argon2_version': 19,
        'memory_kib': memoryKiB,
        'iterations': iterations,
        'parallelism': parallelism,
        'key_bytes': 32,
        'salt': base64Encode(salt),
        'nonce': base64Encode(nonce),
        'password_encoding': 'UTF-8, no normalization',
      };
      key = await Argon2id(
        memory: memoryKiB,
        iterations: iterations,
        parallelism: parallelism,
        hashLength: 32,
      ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
    }
    final headerBytes = utf8.encode(jsonEncode(header));
    Uint8List data;
    if (key != null) {
      final cipher = AesGcm.with256bits();
      try {
        final box = await cipher.encrypt(
          payload,
          secretKey: key,
          nonce: nonce!,
          aad: headerBytes,
        );
        // Verify authenticated encryption before exporting.
        final check = await cipher.decrypt(
          box,
          secretKey: key,
          aad: headerBytes,
        );
        if (sha256.convert(check).toString() != header['payload_sha256']) {
          throw const BackupFailure('integrity');
        }
        data = Uint8List.fromList([...box.cipherText, ...box.mac.bytes]);
      } finally {
        key.destroy();
      }
    } else {
      data = payload;
    }
    final outer = Archive()
      ..addFile(ArchiveFile('header.json', headerBytes.length, headerBytes))
      ..addFile(
        ArchiveFile(
          password == null ? 'payload.zip' : 'payload.bin',
          data.length,
          data,
        ),
      );
    return Uint8List.fromList(ZipEncoder().encode(outer));
  }
}
