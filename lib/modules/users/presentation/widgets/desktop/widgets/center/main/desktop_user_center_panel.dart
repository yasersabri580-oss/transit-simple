import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/center/widgets/center_role_permissions_list_view.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/center/widgets/center_users_list_view.dart';

class UsersCenterPanel extends StatelessWidget {
  const UsersCenterPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      child: BlocSelector<UserUIBloc, UserUIState, int>(
        selector: (state) => state.activeActivityTab,
        builder: (context, tab) {
          return IndexedStack(
            index: tab,
            children: [
              const DesktopCenterUsersListViewPanel(),
              const DesktopCenterRoleAndPermissionListViewPanel(),
            ],
          );
        },
      ),
    );
  }
}
