import 'package:transit/core/notifications/notification_menu_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_drawer/nova_drawer.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_event.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/center/widgets/center_role_permissions_list_view.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/left/widgets/user_access_body_left_panel.dart';
import 'package:transit/modules/users/presentation/widgets/mobile/mobile_access_workspace.dart';

/// Role administration remains available when the employee cannot read users.
class RoleAccessPage extends StatelessWidget {
  const RoleAccessPage({super.key, this.drawerController});

  final NovaDrawerController? drawerController;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => sl<UserBloc>()),
      BlocProvider(create: (_) => UserUIBloc()),
    ],
    child: _RoleAccessView(drawerController: drawerController),
  );
}

class _RoleAccessView extends StatefulWidget {
  const _RoleAccessView({this.drawerController});
  final NovaDrawerController? drawerController;

  @override
  State<_RoleAccessView> createState() => _RoleAccessViewState();
}

class _RoleAccessViewState extends State<_RoleAccessView> {
  bool _roleReadsStarted = false;
  bool _permissionReadsStarted = false;
  bool _userReadsStarted = false;

  void _loadAccessIfPermitted() {
    final access = context.read<AccessibilityBloc>();
    final tenantId = sl<TenantManager>().tenant?.id;
    if (!canAccess(context, 'role.view')) {
      _roleReadsStarted = false;
    } else if (!_roleReadsStarted) {
      _roleReadsStarted = true;
      access
        ..add(LoadRolesEvent())
        ..add(WatchRolesEvent(tenantId: tenantId));
    }
    if (!canAccess(context, 'user.view')) {
      _userReadsStarted = false;
    } else if (!_userReadsStarted) {
      _userReadsStarted = true;
      context.read<UserBloc>()
        ..add(LoadUsersEvent(tenantId: tenantId ?? 0))
        ..add(WatchUsersEvent(tenantId: tenantId ?? 0));
      access
        ..add(GetAllUserRolesEvent())
        ..add(WatchUserRolesEvent(tenantId: tenantId));
    }
    if (!canAccess(context, 'permission.view')) {
      _permissionReadsStarted = false;
    } else if (!_permissionReadsStarted) {
      _permissionReadsStarted = true;
      access
        ..add(WatchPermissionsEvent())
        ..add(LoadPermissionsEvent())
        ..add(LoadRolesPermissionsEvent())
        ..add(WatchRolePermissionsEvent(tenantId: tenantId));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadAccessIfPermitted();
    });
  }

  @override
  Widget build(BuildContext context) {
    final canViewPermissions = canAccess(context, 'permission.view');
    return Scaffold(
      appBar: AppBar(
        leading: widget.drawerController == null
            ? null
            : IconButton(
                icon: const NotificationMenuIcon(),
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
                onPressed: widget.drawerController!.open,
              ),
        title: Text(AppLocalizations.of(context)!.sub_featureRolesPermissions),
      ),
      body: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth < 700) {
            return canViewPermissions
                ? const MobileAccessWorkspace()
                : const AccessBody();
          }
          return Row(
            children: [
              SizedBox(width: 360, child: const AccessBody()),
              if (canViewPermissions)
                const Expanded(
                  child: DesktopCenterRoleAndPermissionListViewPanel(),
                ),
            ],
          );
        },
      ),
    );
  }
}
