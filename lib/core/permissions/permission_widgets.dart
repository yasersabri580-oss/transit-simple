import 'package:flutter/material.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/widgets/app_ui.dart';

class AuthorizationScope extends InheritedNotifier<TenantManager> {
  const AuthorizationScope({
    super.key,
    required TenantManager auth,
    required super.child,
  }) : super(notifier: auth);
}

bool canAccess(BuildContext context, String permission) {
  final scope = context
      .dependOnInheritedWidgetOfExactType<AuthorizationScope>();
  final auth =
      scope?.notifier ??
      (sl.isRegistered<TenantManager>() ? sl<TenantManager>() : null);
  return auth?.can(permission) == true;
}

VoidCallback? permissionAction(
  BuildContext context,
  String permission,
  VoidCallback action,
) {
  if (!canAccess(context, permission)) return null;
  return () {
    if (canAccess(context, permission)) action();
  };
}

class PermissionGate extends StatelessWidget {
  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
  });
  final String permission;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      canAccess(context, permission) ? child : const SizedBox.shrink();
}

class PermissionDeniedSurface extends StatelessWidget {
  const PermissionDeniedSurface({super.key, this.limited = false});
  final bool limited;
  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    final ps = code == 'ps' || code == 'pa';
    return Center(
      child: AppEmptyState(
        icon: Icons.lock_outline,
        title: limited
            ? (code == 'en'
                  ? 'Limited access'
                  : ps
                  ? 'محدود لاسرسی'
                  : 'دسترسی محدود')
            : code == 'en'
            ? 'Access unavailable'
            : ps
            ? 'لاسرسی نشته'
            : 'دسترسی ندارید',
        message: limited
            ? (code == 'en'
                  ? 'Your account has no workspace permissions. You can use the menu to manage your session or log out.'
                  : ps
                  ? 'ستاسو حساب د کار برخو اجازه نه لري. له مېنو څخه خپل حساب اداره یا وتلای شئ.'
                  : 'حساب شما مجوز دسترسی به بخش‌های کاری را ندارد. از منو می‌توانید نشست خود را مدیریت کنید یا خارج شوید.')
            : code == 'en'
            ? 'Your current permissions do not allow this action.'
            : ps
            ? 'ستاسو اوسني واکونه دا کړنه نه اجازه کوي.'
            : 'مجوزهای فعلی شما اجازهٔ این کار را نمی‌دهد.',
      ),
    );
  }
}

class PermissionDestination extends StatelessWidget {
  const PermissionDestination({
    super.key,
    required this.permission,
    required this.child,
  });
  final String permission;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      canAccess(context, permission) ? child : const PermissionDeniedSurface();
}

String? permissionForRoute(String path) {
  if (path == '/settings/application/hidden-parties') return 'party.view';
  if (path.startsWith('/notifications')) return 'notification.view';
  if (path == '/dashboard/home') return 'dashboard.view';
  if (path.startsWith('/settings/users/edit')) return 'user.edit';
  if (path.startsWith('/settings/approvals')) return 'approval.view';
  if (path.startsWith('/settings/users')) return 'user.view';
  if (path.startsWith('/settings/role-permissions') ||
      path.startsWith('/settings/permissions')) {
    return 'permission.view';
  }
  if (path.startsWith('/settings/roles') ||
      path.startsWith('/settings/user-roles')) {
    return 'role.view';
  }
  if (path.startsWith('/finance/branch-remittances'))
    return 'branch_remittance.view';
  if (path.startsWith('/finance/payments')) return 'payment.view';
  if (path.startsWith('/finance/receipts')) return 'receipt.view';
  if (path.startsWith('/finance/expenses')) return 'expense.view';
  if (path.startsWith('/finance/exchange-rates')) return 'exchange_rate.view';
  if (path.startsWith('/accounts')) return 'account.view';
  if (path.startsWith('/fleet/vehicle-drivers')) return 'vehicle.view';
  if (path.startsWith('/fleet/vehicles')) return 'vehicle.view';
  if (path.startsWith('/fleet/drivers') || path.startsWith('/parties')) {
    return 'party.view';
  }
  if (path.startsWith('/shipments/items')) return 'shipment_item.view';
  if (path.startsWith('/shipments') ||
      path.startsWith('/settings/shipment-statuses')) {
    return 'shipment.view';
  }
  if (path.startsWith('/trips')) return 'trip.view';
  if (path.startsWith('/operations/loading')) return 'loading.view';
  if (path.startsWith('/operations/freight')) return 'freight.view';
  // Template design is an administrative draft workspace, not document viewing.
  if (path == '/settings/templates') return 'document.view';
  if (path == '/documents/layout') return 'settings.manage';
  if (path.startsWith('/documents')) return 'document.view';
  if (path.startsWith('/settings/currencies') ||
      path.startsWith('/settings/currency-display')) {
    return 'currency.view';
  }
  if (path == '/settings/income-forms' || path == '/settings/expense-forms')
    return 'settings.manage';
  if (path == '/settings/cargo-units' || path == '/settings/freight') {
    return 'settings.manage';
  }
  if (path == '/settings/application' ||
      path == '/settings/application/updates') return null;
  if (path.startsWith('/settings/application/')) return 'settings.manage';
  if (path.startsWith('/organization/tenants')) return 'company.view';
  return null;
}

/// A shell route is always available to an authenticated session. Use a real
/// page for the initial destination when one is permitted.
String firstAuthorizedDestination(bool Function(String) can) {
  for (final entry in const <(String, String)>[
    ('/dashboard/home', 'dashboard.view'),
    ('/parties', 'party.view'),
    ('/documents', 'document.view'),
    ('/shipments', 'shipment.view'),
    ('/shipments/items', 'shipment_item.view'),
    ('/trips', 'trip.view'),
    ('/operations/loading', 'loading.view'),
    ('/fleet/vehicles', 'vehicle.view'),
    ('/accounts', 'account.view'),
    ('/finance/receipts', 'receipt.view'),
    ('/finance/payments', 'payment.view'),
    ('/finance/expenses', 'expense.view'),
    ('/finance/exchange-rates', 'exchange_rate.view'),
    ('/reports', 'report.operational'),
    ('/reports', 'report.financial'),
    ('/reports', 'report.profit'),
    ('/settings/users', 'user.view'),
    ('/settings/roles', 'role.view'),
    ('/settings/currencies', 'currency.view'),
  ]) {
    if (can(entry.$2)) return entry.$1;
  }
  return '/restricted';
}
