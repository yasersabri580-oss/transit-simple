import 'package:flutter/material.dart' hide SearchBarThemeData;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/left/widgets/user_access_body_left_panel.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/left/widgets/user_filter_body_left_panel.dart';

class UsersLeftPanel extends StatelessWidget {
  final PanelController controller;
  const UsersLeftPanel({super.key, required this.controller});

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
            children: const [UserFilterBody(), AccessBody()],
          );
        },
      ),
    );
  }
}
