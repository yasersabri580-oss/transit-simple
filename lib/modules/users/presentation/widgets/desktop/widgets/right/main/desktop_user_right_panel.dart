import 'package:transit/modules/branches/presentation/branch_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_event.dart';
import 'package:transit/modules/users/presentation/bloc/user_state.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/right/widgets/user_inspector_body_right_panel.dart';
import 'package:transit/modules/users/presentation/widgets/user_admin_reset_button.dart';

class UsersRightPanel extends StatelessWidget {
  final PanelController controller;

  const UsersRightPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      child: BlocSelector<UserBloc, UserState, List<UserModel>>(
        selector: (state) {
          return state.users;
        },
        builder: (context, users) {
          return BlocBuilder<UserUIBloc, UserUIState>(
            buildWhen: (prev, curr) =>
                /*   curr.activeActivityTab == 0 && */
                (prev.activeActivityTab != curr.activeActivityTab ||
                prev.selectedUserUuid != curr.selectedUserUuid),
            builder: (context, state) {
              UserModel? selectedUser = users
                  .where(
                    (element) => element.syncUuid == state.selectedUserUuid,
                  )
                  .firstOrNull;
              return IndexedStack(
                index: 0,
                children: [
                  UserInspectorBody(
                    onUserAction: (value) {
                      if (value == UserInspectorAction.transferBranch &&
                          selectedUser?.syncUuid != null) {
                        transferBranchUser(context, selectedUser!.syncUuid!);
                      }
                      if (value == UserInspectorAction.resetPassword &&
                          selectedUser?.syncUuid != null) {
                        final userUuid = selectedUser!.syncUuid!;
                        final l = AppLocalizations.of(context)!;
                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) => AppDialog(
                            title: l.adminResetSend,
                            content: UserAdminResetButton(userUuid: userUuid),
                            actions: [
                              AppButton(
                                label: l.cat_cancel,
                                variant: AppButtonVariant.text,
                                onPressed: () => Navigator.of(dialogContext).pop(),
                              ),
                            ],
                          ),
                        );
                      }
                      if (value == UserInspectorAction.delete) {
                        context.read<UserBloc>().add(
                          DeleteUserEvent(
                            syncUuid: selectedUser?.syncUuid ?? '',
                          ),
                        );
                      }
                    },

                    selectedUser: selectedUser,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
