import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/date/tenant_calendar.dart';
import 'package:transit/core/helper/date_conversion_helper.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/auth/data/auth_sessions_repository.dart';
import 'package:transit/modules/auth/presentation/cubit/auth_sessions_cubit.dart';

class AuthSessionsPage extends StatelessWidget {
  const AuthSessionsPage({super.key});

  String _deviceName(AuthSessionRecord session, AppLocalizations l) {
    if (session.deviceName.isNotEmpty) return session.deviceName;
    return switch (session.platform) {
      'android' => l.sessionAndroidDevice,
      'windows' => l.sessionWindowsComputer,
      'ios' || 'macos' => l.sessionAppleDevice,
      'web' => l.sessionWebBrowser,
      _ => l.sessionUnknownDevice,
    };
  }

  String _platform(AuthSessionRecord session, AppLocalizations l) =>
      switch (session.platform) {
        'android' => l.sessionAndroidDevice,
        'windows' => l.sessionWindowsComputer,
        'ios' || 'macos' => l.sessionAppleDevice,
        'web' => l.sessionWebBrowser,
        _ => l.sessionUnknownDevice,
      };

  String _time(BuildContext context, DateTime? value) {
    if (value == null) return '—';
    final local = value.toLocal();
    // An isolated preview may not have loaded a tenant yet.
    CalendarType calendar;
    try {
      calendar = TenantCalendar.resolve(CalendarType.shamsiAfg);
    } catch (_) {
      calendar = CalendarType.shamsiAfg;
    }
    final date = DateConversionHelper.format(
      local,
      calendar,
      style: DateFormatStyle.long,
    );
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
    );
    return '$date · $time';
  }

  Future<bool> _confirm(BuildContext context, String title) async {
    final l = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AppDialog(
            title: title,
            content: const SizedBox.shrink(),
            actions: [
              AppButton(
                label: l.sessionCancel,
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
              AppButton(
                label: l.sessionConfirm,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<String?> _confirmCompany(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final form = GlobalKey<FormState>();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AppDialog(
          title: l.sessionConfirmCompany,
          content: Form(
            key: form,
            child: AppTextField(
              label: l.sessionPassword,
              controller: controller,
              obscureText: true,
              autofocus: true,
              validator: (value) =>
                  value == null || value.isEmpty ? l.sessionPassword : null,
            ),
          ),
          actions: [
            AppButton(
              label: l.sessionCancel,
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            AppButton(
              label: l.sessionConfirm,
              variant: AppButtonVariant.danger,
              onPressed: () {
                if (form.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text);
                }
              },
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Widget _sessionCard(
    BuildContext context,
    AuthSessionRecord item, {
    required bool admin,
    required bool canRevoke,
    bool showUserAction = false,
  }) {
    final l = AppLocalizations.of(context)!;
    final status = item.revokedAt != null
        ? l.sessionRevoked
        : item.isActive
        ? l.sessionActive
        : l.sessionExpired;
    final active = item.isActive && !item.isCurrent && canRevoke;
    final name = _deviceName(item, l);
    final cs = Theme.of(context).colorScheme;
    final tone = item.revokedAt != null
        ? cs.error
        : item.isActive
        ? cs.primary
        : cs.onSurfaceVariant;
    final deviceIcon = switch (item.platform) {
      'android' || 'ios' => Icons.smartphone_outlined,
      'windows' || 'macos' => Icons.laptop_outlined,
      'web' => Icons.language_outlined,
      _ => Icons.devices_other_outlined,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      color: item.isCurrent
          ? Color.alphaBlend(cs.primary.withAlpha(12), cs.surface)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cs.primary.withAlpha(18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(deviceIcon, color: cs.primary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      _platform(item, l),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: tone.withAlpha(18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      status,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: tone, fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (item.isCurrent)
                    Text(
                      l.sessionCurrentDevice,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: cs.primary),
                    ),
                ],
              ),
            ],
          ),
          if (admin && (item.userName?.isNotEmpty ?? false)) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(item.userName!),
            if (item.userEmail?.isNotEmpty ?? false) Text(item.userEmail!),
          ],
          const SizedBox(height: AppSpacing.sm),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.login_rounded, size: 17, color: cs.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '${l.sessionSignedIn}: ${_time(context, item.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.history_rounded, size: 17, color: cs.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '${l.sessionLastActive}: ${_time(context, item.lastSeenAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (active || showUserAction && canRevoke) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.end,
                children: [
                  if (active)
                    AppButton(
                      label: l.sessionTerminate,
                      variant: AppButtonVariant.text,
                      onPressed: () async {
                        if (!await _confirm(
                          context,
                          l.sessionConfirmTerminate,
                        )) {
                          return;
                        }
                        if (!context.mounted) return;
                        final cubit = context.read<AuthSessionsCubit>();
                        if (admin) {
                          await cubit.revokeTenant(item.uuid);
                        } else {
                          await cubit.revokeOwn(
                            item.uuid,
                            includeTenant: sl<TenantManager>().can(
                              'session.view_all',
                            ),
                          );
                        }
                      },
                    ),
                  if (showUserAction && canRevoke && item.userUuid != null)
                    AppButton(
                      label: l.sessionTerminateUser,
                      variant: AppButtonVariant.text,
                      onPressed: () async {
                        if (!await _confirm(context, l.sessionConfirmUser) ||
                            !context.mounted) {
                          return;
                        }
                        final manager = sl<TenantManager>();
                        final self =
                            manager.currentUser?.syncUuid == item.userUuid;
                        final token = manager.token;
                        final success = await context
                            .read<AuthSessionsCubit>()
                            .revokeTenantUser(item.userUuid!, reload: !self);
                        if (self && success && token != null) {
                          await DioClient().authInterceptor.expireSession(
                            token,
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _error(BuildContext context, {required bool admin}) {
    final l = AppLocalizations.of(context)!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.sessionLoadFailed),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l.sessionRetry,
            onPressed: admin
                ? context.read<AuthSessionsCubit>().loadTenant
                : () => context.read<AuthSessionsCubit>().load(
                    includeTenant: sl<TenantManager>().can('session.view_all'),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final manager = sl<TenantManager>();
    final canManage = manager.can('session.view_all');
    final canRevoke = manager.can('session.revoke');
    return AppPageScaffold(
      appBar: AppBar(title: Text(l.sessionDevicesTitle)),
      body: AppResponsiveContent(
        child: BlocBuilder<AuthSessionsCubit, AuthSessionsState>(
          builder: (context, state) {
            final seenUsers = <String>{};
            final userActionSessionIds = <String>{};
            for (final item in state.tenant) {
              final user = item.userUuid;
              if (item.isActive && user != null && seenUsers.add(user)) {
                userActionSessionIds.add(item.uuid);
              }
            }
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.loading && state.own.isEmpty)
                    const Center(child: CircularProgressIndicator())
                  else if (state.error)
                    _error(context, admin: false)
                  else if (state.own.isEmpty)
                    AppCard(child: Text(l.sessionNoDevices))
                  else ...[
                    AppPanel(
                      color: Color.alphaBlend(
                        Theme.of(context).colorScheme.primary.withAlpha(14),
                        Theme.of(context).colorScheme.surface,
                      ),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.devices_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l.sessionDevicesTitle,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary
                                      .withAlpha(23),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  '${state.own.where((s) => s.isActive).length}'
                                  ' / ${state.own.length}',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            Localizations.localeOf(context).languageCode == 'en'
                                ? 'Active sessions / listed devices'
                                : Localizations.localeOf(context).languageCode ==
                                        'ps'
                                ? 'فعالې ناستې / ثبت شوې وسیلې'
                                : 'نشست‌های فعال / دستگاه‌های نمایش‌داده‌شده',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme.onSurfaceVariant,
                                ),
                          ),
                          if (state.own.where(
                            (s) => s.isActive && !s.isCurrent,
                          ).isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: AppButton(
                          label: l.sessionTerminateOthers,
                          variant: AppButtonVariant.outline,
                          icon: Icons.logout_outlined,
                          onPressed: state.busy
                              ? null
                              : () async {
                                  if (!await _confirm(
                                    context,
                                    l.sessionConfirmOthers,
                                  )) {
                                    return;
                                  }
                                  if (!context.mounted) return;
                                  await context
                                      .read<AuthSessionsCubit>()
                                      .revokeOthers(includeTenant: canManage);
                                },
                        ),
                      ),

                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.sm,
                      children: [
                        for (final item in state.own)
                          _sessionCard(
                            context,
                            item,
                            admin: false,
                            canRevoke: !state.busy,
                          ),
                      ],
                    ),
                    if (state.nextOwnOffset != null && !state.loading)
                      Align(
                        alignment: AlignmentDirectional.center,
                        child: AppButton(
                          label: l.sessionMore,
                          variant: AppButtonVariant.text,
                          onPressed: context.read<AuthSessionsCubit>().moreOwn,
                        ),
                      ),
                  ],
                  if (state.actionError) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(l.sessionActionFailed),
                  ],
                  if (canManage) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l.sessionTenantTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (state.adminError) ...[
                      _error(context, admin: true),
                    ] else if (state.tenant.isEmpty && !state.adminLoading) ...[
                      AppCard(child: Text(l.sessionNoTenant)),
                    ] else ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.sm,
                        children: [
                          for (final item in state.tenant)
                            _sessionCard(
                              context,
                              item,
                              admin: true,
                              canRevoke:
                                  canRevoke &&
                                  !state.busy &&
                                  (manager.isOwner ||
                                      item.userUuid != manager.ownerUserUuid),
                              showUserAction: userActionSessionIds.contains(
                                item.uuid,
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (state.adminLoading)
                      const Center(child: CircularProgressIndicator()),
                    if (state.nextAdminOffset != null && !state.adminLoading)
                      Align(
                        alignment: AlignmentDirectional.center,
                        child: AppButton(
                          label: l.sessionMore,
                          variant: AppButtonVariant.text,
                          onPressed: context
                              .read<AuthSessionsCubit>()
                              .moreTenant,
                        ),
                      ),
                    if (manager.isOwner) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: AppButton(
                          label: l.sessionTerminateCompany,
                          variant: AppButtonVariant.danger,
                          onPressed: state.busy
                              ? null
                              : () async {
                                  final password = await _confirmCompany(
                                    context,
                                  );
                                  if (password == null || !context.mounted) {
                                    return;
                                  }
                                  final token = manager.token;
                                  final success = await context
                                      .read<AuthSessionsCubit>()
                                      .revokeCompany(password);
                                  if (success && token != null) {
                                    await DioClient().authInterceptor
                                        .expireSession(token);
                                  }
                                },
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
