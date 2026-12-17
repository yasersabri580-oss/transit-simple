import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/data/user_admin_reset_repository.dart';
import 'package:transit/modules/users/presentation/cubit/user_admin_reset_cubit.dart';

class UserAdminResetButton extends StatelessWidget {
  const UserAdminResetButton({super.key, required this.userUuid});
  final String userUuid;

  @override
  Widget build(BuildContext context) {
    if (!canAccess(context, 'user.password.reset') || userUuid.isEmpty) {
      return const SizedBox.shrink();
    }
    return AppErrorBoundary(
      builder: (_) => BlocProvider(
        create: (_) =>
            UserAdminResetCubit(UserAdminResetRepository(sl<DioClient>())),
        child: BlocBuilder<UserAdminResetCubit, UserAdminResetState>(
          builder: (context, state) {
            final l = AppLocalizations.of(context)!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: l.adminResetSend,
                  variant: AppButtonVariant.text,
                  loading: state.status == UserAdminResetStatus.sending,
                  onPressed: state.status == UserAdminResetStatus.sending
                      ? null
                      : () =>
                            context.read<UserAdminResetCubit>().send(userUuid),
                ),
                if (state.status == UserAdminResetStatus.sent)
                  Text(l.adminResetSent),
                if (state.status == UserAdminResetStatus.failed)
                  Text(
                    state.errorCode == 429
                        ? l.passwordWait
                        : l.adminResetFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
