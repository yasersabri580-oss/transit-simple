import 'installation_platform.dart';
import 'package:flutter/services.dart';
import 'package:transit/modules/auth/data/datasource/auth_local_data_source.dart';

/// Android's noBackupFilesDir survives process death/update, but not uninstall.
/// A copied SQLite file cannot carry a session into a different installation.
class InstallationSessionGuard {
  static const channel = MethodChannel('com.transit.app/local_backup');
  static Future<String?> deviceInstallationId() async {
    if (!isAndroidDevice) return null;
    return channel.invokeMethod<String>('installationId');
  }

  static Future<void> check(AuthLocalDataSource local, String id) async {
    const key = 'auth.device_installation';
    final saved = await local.db.getAppSetting(key);
    if (saved?.value == id) return;
    await local.db.transaction(() async {
      await local.clearAuth();
      await local.db.deleteAppSetting('login_preferences');
      await local.db.upsertAppSetting(key: key, value: id);
    });
  }
}
