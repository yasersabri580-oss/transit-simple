import 'dart:typed_data';
import 'package:google_sign_in/google_sign_in.dart';
import 'backup_container.dart';
import 'google_drive_api.dart';
import 'local_backup_service.dart';

const _scopes = ['https://www.googleapis.com/auth/drive.file'];

class GoogleDriveBackupService {
  GoogleDriveBackupService(this.local, {required this.initialize});
  final LocalBackupService local;
  final Future<void> Function() initialize;
  GoogleSignInAccount? _account;
  (int, String, String)? _identity;
  String? get email => _identity != null && _identity == local.context.authorizedIdentity ? _account?.email : null;
  Future<String?> restore() async {
    // Explicit connection after process restart prevents accidental cross-account reuse.
    return email;
  }
  Future<String> connect() async {
    final identity = local.context.authorizedIdentity;
    if (identity == null) throw const BackupFailure('permission');
    await initialize();
    final account = await GoogleSignIn.instance.authenticate();
    await account.authorizationClient.authorizeScopes(_scopes);
    if (identity != local.context.authorizedIdentity) throw const BackupFailure('permission');
    _identity = identity; _account = account;
    return account.email;
  }
  Future<void> disconnect() async {
    _guard();
    await GoogleSignIn.instance.disconnect();
    _account = null; _identity = null;
  }
  void Function() _guard() {
    final identity = _identity, account = _account;
    void check() {
      if (identity == null || account == null || identity != local.context.authorizedIdentity ||
          identity != _identity || account != _account) throw const BackupFailure('permission');
    }
    check(); return check;
  }
  GoogleDriveApi _api(void Function() guard) => GoogleDriveApi(guard: guard,
    authorizationHeaders: () async {
      guard();
      final headers = await _account!.authorizationClient.authorizationHeaders(_scopes);
      guard();
      if (headers == null) throw const BackupFailure('authorization');
      return headers;
    });
  Future<List<DriveBackupFile>> list() async {
    final guard = _guard(), api = _api(guard);
    try { final files = await api.list(); guard(); return files; } finally { api.close(); }
  }
  Future<Uint8List> download(DriveBackupFile file) async {
    final guard = _guard(), api = _api(guard);
    try { final bytes = await api.download(file); guard(); return bytes; } finally { api.close(); }
  }
  Future<SavedBackup> create(String password, {void Function(String)? onStage, void Function(double)? onProgress}) async {
    if (password.runes.length < 12) throw const BackupFailure('password');
    final guard = _guard(), api = _api(guard);
    try {
      final saved = await LocalBackupService(local.context, storage: _DriveStorage(api, guard, onProgress))
        .create(password: password, onStage: (s) => onStage?.call(s == 'saving' ? 'uploading' : s));
      guard();
      if (saved == null) throw const BackupFailure('drive');
      return saved;
    } finally { api.close(); }
  }
}
class _DriveStorage implements BackupStorage {
  _DriveStorage(this.api, this.guard, this.onProgress);
  final GoogleDriveApi api;
  final void Function() guard;
  final void Function(double)? onProgress;

  @override
  Future<BackupDestination?> destination() async =>
      const BackupDestination('google-drive', 'Transit Simple Backups');

  @override
  Future<BackupDestination?> chooseDestination() => destination();

  @override
  Future<void> locate() async {}

  @override
  Future<SavedBackup> save(String filename, Uint8List bytes) async {
    guard();
    final file = await api.upload(filename, bytes, onProgress: onProgress);
    guard();
    return SavedBackup(file.id, file.name, file.size, 'Transit Simple Backups');
  }
}
