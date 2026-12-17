import 'package:transit/l10n/app_localizations.dart';
import 'permission_strings.dart';

String userRoleLabel(String role, String language) {
  final ps = language == 'ps' || language == 'pa';
  return switch (role) {
    'finance' =>
      language == 'en'
          ? 'Finance'
          : ps
          ? 'مالي'
          : 'مالی',
    'employee' =>
      language == 'en'
          ? 'Employee'
          : ps
          ? 'کارکوونکی'
          : 'کارمند',
    'admin' =>
      language == 'en'
          ? 'Owner'
          : ps
          ? 'مالک'
          : 'مالک',
    _ => role,
  };
}

/// Translate system-owned roles without changing custom role names.
String userDisplayRole(String name, String? displayName, String language) {
  final normalized = name.toLowerCase();
  if (const {'admin', 'finance', 'employee'}.contains(normalized)) {
    return userRoleLabel(normalized, language);
  }
  final display = displayName?.trim();
  return display != null && display.isNotEmpty ? display : name;
}

/// Never expose internal status values in the user-facing interface.
String userStatusLabel(String? status, AppLocalizations l10n) {
  final labels = RolesL10n(l10n.localeName);
  return switch (status?.toLowerCase()) {
    'active' => l10n.common_active,
    'inactive' => l10n.common_inactive,
    'suspended' => l10n.user_suspended,
    'blocked' => labels.blocked,
    'banned' => labels.banned,
    _ => l10n.common_unknown,
  };
}
