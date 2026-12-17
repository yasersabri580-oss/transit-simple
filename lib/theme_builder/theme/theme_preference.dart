import 'package:flutter/material.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/di/di.dart';
import 'theme_state.dart';

/// Persists and restores the user's chosen [ThemeVariant].
///
/// Uses the shared Drift app-settings table.
class ThemePreference {
  ThemePreference._();

  static const _kThemeVariantKey = 'theme_variant';

  /// Saves [variant] to disk. Fire-and-forget safe; errors are logged
  /// but do not propagate so UI is never blocked.
  static Future<void> save(ThemeVariant variant) async {
    try {
      await sl<AppDatabase>().upsertAppSetting(
        key: _kThemeVariantKey,
        value: variant.name,
      );
    } catch (e, st) {
      // Non-fatal: worst case the next launch reverts to light.
      debugPrint('[ThemePreference] save() failed: $e\n$st');
    }
  }

  /// Returns the previously saved [ThemeVariant], or [ThemeVariant.light]
  /// when nothing has been saved yet (first launch / cleared storage).
  static Future<ThemeVariant> load() async {
    try {
      final raw = (await sl<AppDatabase>().getAppSetting(
        _kThemeVariantKey,
      ))?.value;
      if (raw == null) return ThemeVariant.light;

      return ThemeVariant.values.firstWhere(
        (v) => v.name == raw,
        orElse: () => ThemeVariant.light, // graceful fallback on corrupt value
      );
    } catch (e, st) {
      debugPrint('[ThemePreference] load() failed: $e\n$st');
      return ThemeVariant.light;
    }
  }
}
