import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/sync/bloc/sync_control_cubit.dart';
import 'package:transit/core/sync/widget/sync_control_ui.dart';
import 'package:transit/l10n/app_localizations.dart';

import '../app_error_boundary.dart';
import '../app_tokens.dart';
import '../primitives/app_button.dart';

/// Actions for full-width desktop data pages. Refresh reads the current source;
/// sync runs the existing scoped application sync engine before refreshing.
class AppDesktopListActions extends StatelessWidget {
  const AppDesktopListActions({
    super.key,
    required this.onRefresh,
    this.primaryAction,
    this.isRefreshing = false,
    this.isOffline = false,
  });

  final VoidCallback onRefresh;
  final Widget? primaryAction;
  final bool isRefreshing;
  final bool isOffline;

  @override
  Widget build(BuildContext context) => AppErrorBoundary(
    builder: (context) {
      final l = AppLocalizations.of(context)!;
      return BlocBuilder<SyncControlCubit, SyncControlState>(
        bloc: sl<SyncControlCubit>(),
        builder: (context, sync) => Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppButton(
              label: l.common_refresh,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outline,
              loading: isRefreshing,
              onPressed: isRefreshing ? null : onRefresh,
            ),
            AppButton(
              label: l.sync_start_sync,
              icon: Icons.sync_rounded,
              variant: AppButtonVariant.secondary,
              loading: sync.busy,
              onPressed: isOffline || sync.busy
                  ? null
                  : () async {
                      final control = sl<SyncControlCubit>();
                      await syncAction(context, control.synchronizeAll);
                      if (context.mounted && control.state.error == null) {
                        onRefresh();
                      }
                    },
            ),
            if (primaryAction != null) primaryAction!,
          ],
        ),
      );
    },
  );
}
