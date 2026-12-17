import 'package:transit/core/notifications/notification_menu_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_drawer/nova_drawer.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/center/main/desktop_user_center_panel.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/right/main/desktop_user_right_panel.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/left/main/desktop_user_left_panel.dart';

class DesktopUserWorkspace extends StatefulWidget {
  final int tenantId;
  final NovaDrawerController? drawerController;
  final VoidCallback onAdd;
  final Future<void> Function() onRefresh;
  const DesktopUserWorkspace({
    super.key,
    required this.tenantId,
    this.drawerController,

    required this.onAdd,

    required this.onRefresh,
  });

  @override
  State<DesktopUserWorkspace> createState() => _DesktopUserWorkspaceState();
}

class _DesktopUserWorkspaceState extends State<DesktopUserWorkspace> {
  final ShellController _shell = ShellController(
    leftWidth: 280,
    leftMaxWidth: 280,
    leftMinWidth: 280,
    rightWidth: 320,
    bottomHeight: 200,
    bottomVisible: false,
  );

  @override
  void dispose() {
    _shell.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      //  drawerController.toggleVisibility();
      context.read<UserUIBloc>().add(SetShellEvent(_shell));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ShellTokens t = ShellTokens.of(context);
    return DesktopShellScaffold(
      controller: _shell,

      // ── activity bar ────────────────────────────────────────────────────
      activityBar: BlocSelector<UserUIBloc, UserUIState, int>(
        selector: (state) {
          return state.activeActivityTab;
        },
        builder: (context, index) {
          return DesktopActivityBar(
            selectedIndex: index,
            onItemTap: (value) {
              if (value != null) {
                context.read<UserUIBloc>().add(
                  SetActiveActivityTabEvent(value),
                );
                if (value == 0) {
                  _shell.right.setVisible(true);
                } else {
                  _shell.right.setVisible(false);
                }
              }
            },
            topItems: <ActivityBarItem>[
              ActivityBarItem(
                icon: Icons.people_outline_rounded,
                tooltip: l10n.user_users,
              ),
              ActivityBarItem(
                icon: Icons.admin_panel_settings_outlined,
                tooltip: l10n.sub_featureRolesPermissions,
              ),
            ],
            bottomItems: <ActivityBarItem>[
              /*  ActivityBarItem(
                  icon: Icons.person_outline_rounded,
                  tooltip: 'Account',
                ), */
              ActivityBarItem(
                icon: Icons.settings_outlined,
                tooltip: l10n.dash_settings,
              ),
            ],
          );
        },
      ),

      // ── top bar ─────────────────────────────────────────────────────────
      topBar: DesktopTopBar(
        headerWidget: widget.drawerController == null
            ? const SizedBox.shrink()
            : Container(
                width: 38,
                height: 38,

                decoration: BoxDecoration(
                  color: t.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: IconButton(
                  icon: const NotificationMenuIcon(icon: Icons.menu),
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).openAppDrawerTooltip,
                  onPressed: widget.drawerController!.open,
                ),
              ),
        icon: Icons.people_outline_rounded,
        title: l10n.user_users,
        subtitle: '',
        trailing: [
          BlocSelector<UserUIBloc, UserUIState, bool>(
            selector: (state) {
              return !state.isEditingUser;
            },
            builder: (context, showSidebar) {
              if (!showSidebar) return const SizedBox();
              return Row(
                children: [
                  DesktopPanelToggleButton(
                    controller: _shell.left,
                    icon: Icons.vertical_split_rounded,
                    tooltip: l10n.desktopShortcutLeftPanel,
                    shortcutHint: 'Ctrl+B',
                  ),
                  const SizedBox(width: 6),
                ],
              );
            },
          ),

          BlocSelector<UserUIBloc, UserUIState, bool>(
            selector: (state) {
              return !state.isEditingUser;
            },
            builder: (context, showSidebar) {
              if (!showSidebar) return const SizedBox();
              return Row(
                children: [
                  DesktopPanelToggleButton(
                    controller: _shell.right,
                    icon: Icons.view_sidebar_rounded,
                    tooltip: l10n.desktopShortcutRightPanel,
                    shortcutHint: 'Ctrl+Alt+B',
                  ),
                  const SizedBox(width: 6),
                ],
              );
            },
          ),

          BlocSelector<UserUIBloc, UserUIState, bool>(
            selector: (state) {
              return !state.isEditingUser;
            },
            builder: (context, showSidebar) {
              if (!showSidebar) return const SizedBox();
              return Row(
                children: [
                  DesktopPanelToggleButton(
                    controller: _shell.bottom,
                    icon: Icons.expand_rounded,
                    tooltip: l10n.desktopShortcutBottomPanel,
                    shortcutHint: 'Ctrl+`',
                  ),
                  const SizedBox(width: 6),
                ],
              );
            },
          ),

          DesktopAddButton(label: l10n.user_add, onTap: widget.onAdd),
        ],
      ),

      // ── left panel ──────────────────────────────────────────────────────
      left: UsersLeftPanel(controller: _shell.left),
      // ── centre ──────────────────────────────────────────────────────────
      center: UsersCenterPanel(),

      // ── right panel ─────────────────────────────────────────────────────
      right: UsersRightPanel(controller: _shell.right),

      // ── bottom panel ────────────────────────────────────────────────────
      bottom: DesktopBottomPanel(
        shellController: _shell,
        tabs: [
          /*  DesktopBottomPanelTab(
            icon: Icons.terminal_rounded,
            label: 'Activity',
            content: UsersActivityLogView(users: widget.users),
          ), */
        ],
      ),

      enableShortcuts: true,
    );
  }
}
