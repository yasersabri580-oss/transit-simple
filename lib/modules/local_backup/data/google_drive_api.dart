import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'backup_container.dart';

class DriveBackupFile {
  const DriveBackupFile(
    this.id,
    this.name,
    this.createdAt,
    this.size, [
    this.md5Checksum,
  ]);
  final String id;
  final String name;
  final DateTime? createdAt;
  final int size;
  final String? md5Checksum;

  factory DriveBackupFile.fromJson(Map<String, dynamic> value) =>
      DriveBackupFile(
        value['id'] as String,
        value['name'] as String? ?? '',
        DateTime.tryParse(value['createdTime'] as String? ?? ''),
        int.tryParse(value['size']?.toString() ?? '') ?? 0,
        value['md5Checksum'] as String?,
      );
}

/// Drive v3 access is limited to files this OAuth app created with drive.file.
/// The access token is obtained afresh for each request and is never persisted.
class GoogleDriveApi {
  GoogleDriveApi({
    required Future<Map<String, String>> Function() authorizationHeaders,
    required void Function() guard,
    http.Client? client,
  }) : _authorizationHeaders = authorizationHeaders,
       _guard = guard,
       _client = client ?? http.Client();

  final Future<Map<String, String>> Function() _authorizationHeaders;
  final void Function() _guard;
  final http.Client _client;

  void close() => _client.close();

  Future<http.StreamedResponse> _send(http.Request request) async {
    _guard();
    final headers = await _authorizationHeaders();
    _guard();
    request.headers.addAll(headers);
    try {
      return await _client.send(request).timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const BackupFailure('offline');
    } catch (_) {
      throw const BackupFailure('offline');
    }
  }

  Future<Map<String, dynamic>> _json(http.StreamedResponse response) async {
    if (response.statusCode == 401 || response.statusCode == 403) {
      await response.stream.drain<void>();
      throw const BackupFailure('authorization');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      await response.stream.drain<void>();
      throw const BackupFailure('drive');
    }
    try {
      return jsonDecode(await response.stream.bytesToString())
          as Map<String, dynamic>;
    } catch (_) {
      throw const BackupFailure('drive');
    }
  }

  Future<List<Map<String, dynamic>>> _find(String query) async {
    final result = <Map<String, dynamic>>[];
    String? pageToken;
    do {
      final uri = Uri.https('www.googleapis.com', '/drive/v3/files', {
        'q': query,
        'spaces': 'drive',
        'fields': 'nextPageToken,files(id,name,size,createdTime,md5Checksum)',
        'pageSize': '100',
        if (pageToken != null) 'pageToken': pageToken,
      });
      final body = await _json(await _send(http.Request('GET', uri)));
      result.addAll(
        (body['files'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>(),
      );
      pageToken = body['nextPageToken'] as String?;
    } while (pageToken != null);
    return result;
  }

  Future<String> ensureFolder() async {
    final existing = await _folders();
    if (existing.isNotEmpty) return existing.first['id'] as String;
    final request =
        http.Request(
            'POST',
            Uri.https('www.googleapis.com', '/drive/v3/files', {
              'fields': 'id',
            }),
          )
          ..headers['Content-Type'] = 'application/json; charset=UTF-8'
          ..body = jsonEncode({
            'name': 'Transit Simple Backups',
            'mimeType': 'application/vnd.google-apps.folder',
          });
    final body = await _json(await _send(request));
    return body['id'] as String;
  }

  Future<List<DriveBackupFile>> list() async {
    final folders = await _folders();
    // Listing backups must not create anything in the user's Drive.
    if (folders.isEmpty) return const [];
    final files = <Map<String, dynamic>>[];
    for (final folder in folders) {
      files.addAll(
        await _find("'${folder['id']}' in parents and trashed = false"),
      );
    }
    final backups = files
        .map(DriveBackupFile.fromJson)
        .where((f) => f.name.endsWith('.transitsimplebackup'))
        .toList();
    backups.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    return backups;
  }

  Future<Uint8List> download(DriveBackupFile file) async {
    if (!file.name.endsWith('.transitsimplebackup') ||
        file.id.isEmpty ||
        file.size <= 0 ||
        file.md5Checksum == null ||
        file.size > 80 * 1024 * 1024) {
      throw const BackupFailure('integrity');
    }
    final response = await _send(
      http.Request(
        'GET',
        Uri.https('www.googleapis.com', '/drive/v3/files/${file.id}', {
          'alt': 'media',
        }),
      ),
    );
    if (response.statusCode != 200) {
      await _json(response);
      throw const BackupFailure('drive');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      builder.add(chunk);
      if (builder.length > 80 * 1024 * 1024) {
        throw const BackupFailure('too_large');
      }
    }
    _guard();
    final bytes = builder.takeBytes();
    if (bytes.length != file.size ||
        md5.convert(bytes).toString() != file.md5Checksum) {
      throw const BackupFailure('integrity');
    }
    return bytes;
  }

  Future<List<Map<String, dynamic>>> _folders() => _find(
    "name = 'Transit Simple Backups' and "
    "mimeType = 'application/vnd.google-apps.folder' and trashed = false",
  );

  Future<DriveBackupFile> upload(
    String filename,
    Uint8List bytes, {
    void Function(double)? onProgress,
  }) async {
    if (!filename.endsWith('.transitsimplebackup') || bytes.isEmpty) {
      throw const BackupFailure('integrity');
    }
    final folder = await ensureFolder();
    final init =
        http.Request(
            'POST',
            Uri.https('www.googleapis.com', '/upload/drive/v3/files', {
              'uploadType': 'resumable',
              'fields': 'id,name,size,createdTime,md5Checksum',
            }),
          )
          ..headers['Content-Type'] = 'application/json; charset=UTF-8'
          ..headers['X-Upload-Content-Type'] = 'application/octet-stream'
          ..headers['X-Upload-Content-Length'] = '${bytes.length}'
          ..body = jsonEncode({
            'name': filename,
            'parents': [folder],
            'mimeType': 'application/octet-stream',
          });
    final started = await _send(init);
    if (started.statusCode == 401 || started.statusCode == 403) {
      await started.stream.drain<void>();
      throw const BackupFailure('authorization');
    }
    final location = started.headers['location'];
    await started.stream.drain<void>();
    if (started.statusCode != 200 || location == null) {
      throw const BackupFailure('drive');
    }
    final session = Uri.tryParse(location);
    if (session == null ||
        session.scheme != 'https' ||
        session.host != 'www.googleapis.com') {
      throw const BackupFailure('drive');
    }
    const chunkSize = 1024 * 1024;
    var offset = 0;
    var stalls = 0;
    Map<String, dynamic>? completed;
    while (completed == null) {
      if (offset == bytes.length) {
        final status = await _status(session, bytes.length);
        if (status.statusCode == 200 || status.statusCode == 201) {
          completed = await _json(status);
          break;
        }
        await status.stream.drain<void>();
        throw const BackupFailure('drive');
      }
      final end = (offset + chunkSize).clamp(0, bytes.length);
      final request = http.Request('PUT', session)
        ..headers['Content-Range'] = 'bytes $offset-${end - 1}/${bytes.length}'
        ..headers['Content-Type'] = 'application/octet-stream'
        ..bodyBytes = bytes.sublist(offset, end);
      http.StreamedResponse response;
      try {
        response = await _send(request);
      } on BackupFailure catch (failure) {
        if (failure.code != 'offline') rethrow;
        response = await _status(session, bytes.length);
      }
      if (response.statusCode == 200 || response.statusCode == 201) {
        completed = await _json(response);
        break;
      }
      if (response.statusCode == 308) {
        final next = _nextOffset(response.headers['range']);
        await response.stream.drain<void>();
        stalls = next == offset ? stalls + 1 : 0;
        if (next < offset || next > bytes.length || stalls > 3) {
          throw const BackupFailure('drive');
        }
        offset = next;
        onProgress?.call(offset / bytes.length);
        continue;
      }
      if (response.statusCode >= 500 && stalls++ < 3) {
        await response.stream.drain<void>();
        final status = await _status(session, bytes.length);
        if (status.statusCode == 200 || status.statusCode == 201) {
          completed = await _json(status);
        } else if (status.statusCode == 308) {
          offset = _nextOffset(status.headers['range']);
          await status.stream.drain<void>();
          onProgress?.call(offset / bytes.length);
        } else {
          await status.stream.drain<void>();
          throw const BackupFailure('drive');
        }
        continue;
      }
      await _json(response);
      throw const BackupFailure('drive');
    }
    _guard();
    final file = DriveBackupFile.fromJson(completed);
    if (file.name != filename ||
        file.size != bytes.length ||
        (completed['md5Checksum'] != null &&
            completed['md5Checksum'] != md5.convert(bytes).toString())) {
      throw const BackupFailure('integrity');
    }
    // A full readback proves that the saved encrypted container is byte-for-byte
    // identical. No decrypted data or temporary files are created.
    final downloaded = await _send(
      http.Request(
        'GET',
        Uri.https('www.googleapis.com', '/drive/v3/files/${file.id}', {
          'alt': 'media',
        }),
      ),
    );
    if (downloaded.statusCode != 200) {
      await _json(downloaded);
      throw const BackupFailure('drive');
    }
    final digest = await sha256.bind(downloaded.stream).first;
    if (digest != sha256.convert(bytes)) {
      throw const BackupFailure('integrity');
    }
    onProgress?.call(1);
    return file;
  }

  Future<http.StreamedResponse> _status(Uri session, int size) {
    final request = http.Request('PUT', session)
      ..headers['Content-Range'] = 'bytes */$size';
    return _send(request);
  }

  static int _nextOffset(String? range) {
    final match = RegExp(r'bytes=0-(\d+)').firstMatch(range ?? '');
    return match == null ? 0 : int.parse(match.group(1)!) + 1;
  }
}
