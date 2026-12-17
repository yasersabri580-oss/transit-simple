import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:transit/core/auth/installation_session_guard.dart';
import 'package:uuid/uuid.dart';

/// Display metadata only. The server never uses these fields for authority.
class DeviceSessionMetadata {
  static const _storage = FlutterSecureStorage();
  static const _key = 'auth.session_installation_id';

  static Future<Map<String, String>> read() async {
    final result = <String, String>{};
    try {
      final nativeId =
          defaultTargetPlatform == TargetPlatform.android && !kIsWeb
          ? await InstallationSessionGuard.deviceInstallationId()
          : null;
      final saved = nativeId ?? await _storage.read(key: _key);
      final id = saved != null && Uuid.isValidUUID(fromString: saved)
          ? saved
          : const Uuid().v4();
      if (saved != id && nativeId == null) {
        await _storage.write(key: _key, value: id);
      }
      result['installation_id'] = id;
    } catch (_) {
      // Metadata failure must not block password authentication.
    }

    final platform = kIsWeb
        ? 'web'
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => 'android',
            TargetPlatform.iOS => 'ios',
            TargetPlatform.windows => 'windows',
            TargetPlatform.macOS => 'macos',
            TargetPlatform.linux => 'linux',
            _ => 'web',
          };
    result['platform'] = platform;
    try {
      final info = DeviceInfoPlugin();
      if (platform == 'android') {
        final android = await info.androidInfo;
        result['name'] = android.model;
        result['model'] = android.model;
        result['manufacturer'] = android.manufacturer;
        result['os_version'] = android.version.release;
      } else if (platform == 'ios') {
        final ios = await info.iosInfo;
        result['name'] = ios.name;
        result['model'] = ios.model;
        result['manufacturer'] = 'Apple';
        result['os_version'] = ios.systemVersion;
      }
    } catch (_) {
      // The server and UI have localized platform fallbacks.
    }
    try {
      final app = await PackageInfo.fromPlatform();
      result['app_version'] = '${app.version} (${app.buildNumber})';
    } catch (_) {
      // App version is optional.
    }
    return result;
  }
}
