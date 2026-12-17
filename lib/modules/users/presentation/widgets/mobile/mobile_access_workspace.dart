import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/center/widgets/center_role_permissions_list_view.dart';
import 'package:transit/modules/users/presentation/widgets/desktop/widgets/left/widgets/user_access_body_left_panel.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/permissions_matrix.dart';

/// The existing role list and permission editor, presented as two phone screens.
class MobileAccessWorkspace extends StatelessWidget {
  const MobileAccessWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return AccessBody(
      onRoleSelected: (_) {
        if (!canAccess(context, 'permission.view')) return;
        final accessibilityBloc = context.read<AccessibilityBloc>();
        final userBloc = context.read<UserBloc>();
        final userUiBloc = context.read<UserUIBloc>();
        final languageCubit = context.read<LanguageCubit>();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: accessibilityBloc),
                BlocProvider.value(value: userBloc),
                BlocProvider.value(value: userUiBloc),
                BlocProvider.value(value: languageCubit),
              ],
              child: const _MobileRolePermissionsPage(),
            ),
          ),
        );
      },
    );
  }
}

class _MobileRolePermissionsPage extends StatefulWidget {
  const _MobileRolePermissionsPage();

  @override
  State<_MobileRolePermissionsPage> createState() =>
      _MobileRolePermissionsPageState();
}

class _MobileRolePermissionsPageState
    extends State<_MobileRolePermissionsPage> {
  bool _discardConfirmed = false;

  Future<void> _confirmDiscard(RolesL10n l10n) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    setState(() => _discardConfirmed = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.select(
      (LanguageCubit cubit) => cubit.state.locale.languageCode,
    );
    final l10n = RolesL10n(lang);
    return ValueListenableBuilder<bool>(
      valueListenable: PermissionEditGuard.hasUnsavedChanges,
      builder: (context, dirty, _) => PopScope(
        canPop: !dirty || _discardConfirmed,
        onPopInvoked: (didPop) {
          if (!didPop && dirty) _confirmDiscard(l10n);
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.permissions)),
          body: const DesktopCenterRoleAndPermissionListViewPanel(),
        ),
      ),
    );
  }
}
