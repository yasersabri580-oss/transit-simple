import 'package:transit/core/notifications/notification_menu_icon.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nova_drawer/nova_drawer.dart';
import 'package:transit/core/constants/pages_name.dart';
import 'package:transit/core/cubit/app_bar_cubit.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/core/helper/page_activation.dart';
import 'package:transit/core/helper/responsive.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/responsive/responsive_helper.dart';
import 'package:transit/core/router/app_router.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_event.dart';
import 'package:transit/modules/users/presentation/bloc/user_state.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/main/desktop_user_work_space.dart';
import 'package:transit/modules/users/presentation/widgets/mobile/mobile_access_workspace.dart';
import 'package:transit/modules/users/presentation/widgets/mobile/user_list_widget.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key, this.drawerController});

  final NovaDrawerController? drawerController;

  @override
  Widget build(BuildContext context) {
    final tenantId = sl<TenantManager>().tenant?.id ?? 0;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<UserBloc>()
            ..add(LoadUsersEvent(tenantId: tenantId))
            ..add(WatchUsersEvent(tenantId: tenantId)),
        ),
        BlocProvider(create: (context) => UserUIBloc()),
      ],
      child: _UserView(tenantId: tenantId, drawerController: drawerController),
    );
  }
}

class _UserView extends StatefulWidget {
  final int tenantId;
  final NovaDrawerController? drawerController;
  const _UserView({required this.tenantId, this.drawerController});

  @override
  State<_UserView> createState() => _UserViewState();
}

class _UserViewState extends State<_UserView> with PageAwareMixin {
  UserModel? _selectedUser;

  void _openAddForm(BuildContext context) {
    if (!canAccess(context, 'user.create')) return;
    context.push(AppRouter.userInvitationsPage);
  }

  List<UserModel> users = [];
  bool _roleReadsStarted = false;
  bool _permissionReadsStarted = false;

  void _loadAccessIfPermitted() {
    final access = context.read<AccessibilityBloc>();
    if (!canAccess(context, 'role.view')) {
      _roleReadsStarted = false;
    } else if (!_roleReadsStarted) {
      _roleReadsStarted = true;
      access
        ..add(LoadRolesEvent())
        ..add(WatchRolesEvent(tenantId: widget.tenantId))
        ..add(GetAllUserRolesEvent())
        ..add(WatchUserRolesEvent(tenantId: widget.tenantId));
    }
    if (!canAccess(context, 'permission.view')) {
      _permissionReadsStarted = false;
    } else if (!_permissionReadsStarted) {
      _permissionReadsStarted = true;
      access
        ..add(WatchPermissionsEvent())
        ..add(LoadPermissionsEvent())
        ..add(LoadRolesPermissionsEvent())
        ..add(WatchRolePermissionsEvent(tenantId: widget.tenantId));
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
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final PageProperties pageProperties = PageProperties(
        name: PageNames.users,
        needAddButton: canAccess(context, 'user.create'),
        addButtonName: "user_add_button",
        onAddPressed: () => _openAddForm(context),
        onAppBarDoubleTap: () {},
      );
      context.read<AppBarCubit>().update(
        context.l10n.user_users,
        pageProperties,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final canViewRoles = canAccess(context, 'role.view');

    final page = Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: isDesktop
          ? null
          : AppBar(
              leading: widget.drawerController == null
                  ? null
                  : IconButton(
                      icon: const NotificationMenuIcon(icon: Icons.menu),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).openAppDrawerTooltip,
                      onPressed: widget.drawerController!.open,
                    ),
              title: Text(context.l10n.user_users),
              bottom: TabBar(
                tabs: [
                  Tab(text: context.l10n.user_users),
                  if (canViewRoles)
                    Tab(text: context.l10n.sub_featureRolesPermissions),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.mail_outline),
                  tooltip: context.l10n.inviteTitle,
                  onPressed: () => context.push(AppRouter.userInvitationsPage),
                ),
                IconButton(
                  icon: const Icon(Icons.person_add_outlined),
                  tooltip: context.l10n.user_add,
                  onPressed: permissionAction(
                    context,
                    'user.create',
                    () => _openAddForm(context),
                  ),
                ),
              ],
            ),
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {},
        builder: (context, state) {
          if (state.loadStatus == UserLoadStatus.success &&
              state.mutationStatus == UserMutationStatus.idle) {
            users = state.users;

            if (users.isNotEmpty) {
              final selectedStillExists =
                  _selectedUser != null &&
                  users.any((user) => user.id == _selectedUser!.id);
              if (!selectedStillExists) {
                _selectedUser = users.first;
              }
            } else {
              _selectedUser = null;
            }

            final selectedUser =
                _selectedUser ?? (users.isNotEmpty ? users.first : null);

            context.read<UserUIBloc>().add(
              SelectUserEvent(selectedUser?.syncUuid),
            );
          }

          if (isDesktop) {
            return DesktopUserWorkspace(
              tenantId: widget.tenantId,
              drawerController: widget.drawerController,

              onAdd: () => _openAddForm(context),

              onRefresh: () async {
                context.read<UserBloc>().add(
                  LoadUsersEvent(
                    tenantId: widget.tenantId,
                    refreshFromServer: true,
                  ),
                );
              },
            );
          }

          return TabBarView(
            children: [
              Container(
                width: ResponsiveHelper.of(context).screenWidth,
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: RefreshIndicator(
                  onRefresh: () async {
                    context.read<UserBloc>().add(
                      LoadUsersEvent(
                        tenantId: widget.tenantId,
                        refreshFromServer: true,
                      ),
                    );
                  },
                  child: MobileUserListWidget(
                    tenantId: widget.tenantId,
                    users: state.users,
                    notifier: ValueNotifier(false),
                  ),
                ),
              ),
              if (canViewRoles) const MobileAccessWorkspace(),
            ],
          );
        },
      ),
    );
    return isDesktop
        ? page
        : DefaultTabController(length: canViewRoles ? 2 : 1, child: page);
  }

  @override
  void onPageActivated() {
    final PageProperties pageProperties = PageProperties(
      name: PageNames.users,
      needAddButton: canAccess(context, 'user.create'),
      addButtonName: "user_add_button",
      onAddPressed: () => _openAddForm(context),
      onAppBarDoubleTap: () {},
    );
    context.read<AppBarCubit>().update(context.l10n.user_users, pageProperties);
  }

  @override
  String get pageId => AppRouter.usersPage;
}
