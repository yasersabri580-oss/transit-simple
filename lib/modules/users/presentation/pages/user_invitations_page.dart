import 'package:transit/modules/branches/presentation/branch_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/data/user_invitations_repository.dart';
import 'package:transit/modules/users/presentation/cubit/user_invitations_cubit.dart';
import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:transit/modules/local_finance/presentation/finance_strings.dart';

class _InvitationQueryCubit extends Cubit<AppTableQuery> {
  _InvitationQueryCubit() : super(const AppTableQuery());
  void change(AppTableQuery value) => emit(value);
}

class UserInvitationsPage extends StatefulWidget {
  const UserInvitationsPage({super.key});

  @override
  State<UserInvitationsPage> createState() => _UserInvitationsPageState();
}

class _UserInvitationsPageState extends State<UserInvitationsPage> {
  String? _selectedId;

  String _status(UserInvitation item, AppLocalizations l) =>
      switch (item.status) {
        'pending' => l.invitePending,
        'accepted' => l.inviteAccepted,
        'declined' => l.inviteDeclined,
        'expired' => l.inviteExpired,
        'canceled' => l.inviteCanceled,
        _ => l.invitePending,
      };

  AppStatusTone _tone(UserInvitation item) => switch (item.status) {
    'accepted' => AppStatusTone.success,
    'declined' => AppStatusTone.danger,
    'pending' => AppStatusTone.warning,
    'expired' || 'canceled' => AppStatusTone.neutral,
    _ => AppStatusTone.info,
  };

  IconData _icon(UserInvitation item) => switch (item.status) {
    'accepted' => Icons.check_circle_outline,
    'declined' => Icons.cancel_outlined,
    'pending' => Icons.schedule,
    'expired' => Icons.event_busy_outlined,
    'canceled' => Icons.block_outlined,
    _ => Icons.info_outline,
  };

  String _role(BuildContext context, UserInvitation item) =>
      item.roleCode == 'finance' || item.roleCode == 'employee'
          ? userRoleLabel(item.roleCode, Localizations.localeOf(context).languageCode)
          : item.roleName;

  String _date(DateTime? value) =>
      value == null ? '—' : TenantCalendar.format(value.toLocal());

  AppTableLabels _labels(FinanceStrings s, AppLocalizations l) => AppTableLabels(
    searchHint: s.t('Search invitations', 'جستجوی دعوت‌ها', 'بلنې ولټوئ'),
    columns: s.t('Columns', 'ستون‌ها', 'ستنې'),
    refresh: l.profile_refresh,
    rows: s.t('Rows', 'ردیف‌ها', 'کتارونه'),
    ofLabel: s.t('of', 'از', 'له'),
    selected: s.t('selected', 'انتخاب‌شده', 'ټاکل شوي'),
    clearSelection: s.t('Clear selection', 'پاک‌کردن انتخاب', 'ټاکنه پاکول'),
    resetColumns: s.t('Reset columns', 'بازنشانی ستون‌ها', 'ستنې بیا تنظیم کړئ'),
    emptyTitle: l.inviteEmpty,
    noResultsTitle: s.t('No matching invitations', 'دعوتی پیدا نشد', 'بلنه ونه موندل شوه'),
    noResultsMessage: s.t('Change the search or filter.', 'جستجو یا فیلتر را تغییر دهید.', 'لټون یا چاڼ بدل کړئ.'),
    clearQuery: s.t('Clear search', 'پاک‌کردن جستجو', 'لټون پاک کړئ'),
    errorTitle: l.inviteLoadFailed,
    retry: l.sessionRetry,
    offlineLabel: s.t('Offline', 'آفلاین', 'افلاین'),
    staleTitle: s.t('Data may be old', 'اطلاعات ممکن است قدیمی باشد', 'معلومات ښايي زاړه وي'),
    staleMessage: s.t('Refresh the list when online.', 'فهرست را هنگام اتصال تازه کنید.', 'د انټرنېټ پر مهال لړ تازه کړئ.'),
  );

  Future<void> _openCreate(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: context.read<UserInvitationsCubit>(),
      child: const _CreateInvitationDialog(),
    ),
  );

  Future<void> _details(BuildContext context, UserInvitation item) async {
    if (ResponsiveHelper.of(context).isExpanded) {
      setState(() => _selectedId = item.uuid);
      return;
    }
    final l = AppLocalizations.of(context)!;
    final manager = sl<TenantManager>();
    final cubit = context.read<UserInvitationsCubit>();
    final action = await AppBottomSheet.present<String>(
      context,
      builder: (sheetContext) => AppErrorBoundary(
        builder: (_) => AppBottomSheet(
          title: item.name,
          subtitle: _role(context, item),
          icon: Icons.person_outline,
          expand: false,
          body: _detailBody(sheetContext, item),
          actions: manager.can('user.create') && manager.can('role.assign') &&
                  item.status == 'pending' && !cubit.state.busy
              ? Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppButton(
                      label: l.inviteResend,
                      icon: Icons.refresh,
                      onPressed: () => Navigator.of(sheetContext).pop('resend'),
                    ),
                    AppButton(
                      label: l.inviteCancel,
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.of(sheetContext).pop('cancel'),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    await _performAction(context, item, action);
  }

  Future<void> _performAction(BuildContext context, UserInvitation item, String action) async {
    final l = AppLocalizations.of(context)!;
    final manager = sl<TenantManager>();
    final cubit = context.read<UserInvitationsCubit>();
    if (cubit.isClosed ||
        !manager.can('user.create') || !manager.can('role.assign') ||
        cubit.state.busy || cubit.state.loading || cubit.state.error) return;
    bool stillPending() => cubit.state.items.any(
      (row) => row.uuid == item.uuid && row.status == 'pending',
    );
    if (!stillPending()) return;
    if (action == 'resend') {
      await cubit.resend(item.uuid);
    } else if (action == 'cancel') {
      final yes = await AppDialogs.confirm(
        context,
        title: l.inviteConfirmCancel,
        message: l.inviteConfirmCancelHint,
        cancelLabel: l.sessionCancel,
        confirmLabel: l.inviteCancel,
      );
      if (yes && context.mounted && !cubit.isClosed && !cubit.state.busy &&
          !cubit.state.loading && !cubit.state.error && stillPending() &&
          manager.can('user.create') && manager.can('role.assign')) {
        await cubit.cancel(item.uuid);
      }
    }
  }

  Widget _detailBody(BuildContext context, UserInvitation item) {
    final l = AppLocalizations.of(context)!;
    final s = FinanceStrings.of(context);
    return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppStatusBadge(label: _status(item, l), tone: _tone(item), icon: _icon(item)),
              ),
              AppLabelValue(label: l.user_email, value: item.email, selectable: true),
              AppLabelValue(label: l.inviteDate, value: _date(item.createdAt), compact: true),
              if (item.expiresAt != null)
                AppLabelValue(
                  label: s.t('Expires on', 'تاریخ ختم', 'د پای نېټه'),
                  value: _date(item.expiresAt),
                  compact: true,
                ),
              if (item.deliveryStatus == 'failed' && item.status == 'pending')
                Text(l.inviteDeliveryFailed, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          );
  }

  Widget _desktopDetail(BuildContext context, UserInvitation item, UserInvitationsState state) {
    final l = AppLocalizations.of(context)!;
    final manager = sl<TenantManager>();
    final canAct = manager.can('user.create') && manager.can('role.assign') &&
        item.status == 'pending' && !state.busy && !state.loading && !state.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(item.name, style: Theme.of(context).textTheme.titleMedium,
              maxLines: 2, overflow: TextOverflow.ellipsis)),
            AppIconButton(icon: Icons.close, tooltip: l.sub_close,
              onPressed: () => setState(() => _selectedId = null)),
          ],
        ),
        Text(_role(context, item), style: Theme.of(context).textTheme.bodySmall),
        const AppDivider(),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey('invitation-detail:${item.uuid}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                _detailBody(context, item),
                if (canAct) ...[
                  AppButton(label: l.inviteResend, icon: Icons.refresh,
                    onPressed: () => _performAction(context, item, 'resend')),
                  AppButton(label: l.inviteCancel, variant: AppButtonVariant.outline,
                    onPressed: () => _performAction(context, item, 'cancel')),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context, UserInvitation item) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final name = item.name.trim();
    return AppCard(
      key: ValueKey('invitation:${item.uuid}'),
      padding: const EdgeInsets.all(AppSpacing.xs),
      onTap: () => _details(context, item),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final inlineStatus = constraints.maxWidth >= 330 &&
              MediaQuery.textScalerOf(context).scale(14) <= 17;
          final status = AppStatusBadge(label: _status(item, l), tone: _tone(item), icon: _icon(item));
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              AppAvatar(initials: name.isEmpty ? null : name.characters.first, size: AppAvatarSize.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(item.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(item.email, style: muted, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('${_role(context, item)} · ${_date(item.createdAt)}', style: muted),
                        if (!inlineStatus) status,
                      ],
                    ),
                    if (item.deliveryStatus == 'failed' && item.status == 'pending')
                      Text(l.inviteDeliveryFailed, style: muted?.copyWith(color: theme.colorScheme.error)),
                  ],
                ),
              ),
              if (inlineStatus)
                ConstrainedBox(constraints: BoxConstraints(maxWidth: constraints.maxWidth * .38), child: status),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final s = FinanceStrings.of(context);
    final manager = sl<TenantManager>();
    final canCreate = manager.can('user.create') && manager.can('role.assign');
    final cubit = context.read<UserInvitationsCubit>();
    Future<void> refresh() => cubit.load(includeParties: manager.can('party.view'));
    final desktop = ResponsiveHelper.of(context).isExpanded;
    return AppPageScaffold(
      appBar: AppBar(
        title: Text(l.inviteTitle),
        actions: [
          if (canCreate)
            BlocBuilder<UserInvitationsCubit, UserInvitationsState>(
              builder: (context, state) => AppIconButton(
                icon: Icons.person_add_outlined,
                tooltip: l.inviteNew,
                onPressed: state.roles.isEmpty || state.busy ? null : () => _openCreate(context),
              ),
            ),
        ],
      ),
      body: AppErrorBoundary(
        builder: (_) => AppResponsiveContent(
          maxWidth: double.infinity,
          compactPadding: AppSpacing.xs,
          child: BlocProvider(
            create: (_) => _InvitationQueryCubit(),
            child: BlocBuilder<UserInvitationsCubit, UserInvitationsState>(
              builder: (context, state) => BlocBuilder<_InvitationQueryCubit, AppTableQuery>(
                builder: (context, query) {
                  final filter = context.read<_InvitationQueryCubit>();
                  final search = query.search.trim().toLowerCase();
                  final rows = state.items.where((item) =>
                    (query.filterIds.isEmpty || query.filterIds.contains(item.status)) &&
                    (search.isEmpty || [item.name, item.email, _role(context, item), _status(item, l)]
                      .join(' ').toLowerCase().contains(search)),
                  ).toList(growable: false);
                  final current = query.clampToTotal(rows.length);
                  final page = rows.skip(current.zeroBasedPage * current.pageSize).take(current.pageSize).toList(growable: false);
                  final selected = desktop ? state.items.where((item) => item.uuid == _selectedId).firstOrNull : null;
                  final controls = SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: AppSpacing.xs,
                          children: [
                            for (final entry in <String, String>{
                              '': s.t('All', 'همه', 'ټول'),
                              'pending': l.invitePending,
                              'accepted': l.inviteAccepted,
                              'declined': l.inviteDeclined,
                              'canceled': l.inviteCanceled,
                              'expired': l.inviteExpired,
                            }.entries)
                              AppChip(
                                label: entry.value,
                                dense: true,
                                selected: entry.key.isEmpty ? query.filterIds.isEmpty : query.filterIds.contains(entry.key),
                                onSelected: (_) => filter.change(filter.state.withFilters(
                                  entry.key.isEmpty ? <String>{} : {entry.key},
                                )),
                              ),
                          ],
                        ),
                      );
                  final refreshAction = AppIconButton(icon: Icons.refresh, tooltip: l.profile_refresh,
                    variant: AppIconButtonVariant.tonal, loading: state.loading,
                    onPressed: state.loading ? null : refresh);
                  return AppTableDetailWorkspace(
                    detail: selected == null ? null : _desktopDetail(context, selected, state),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.actionError)
                        Text(l.inviteActionFailed, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      if (state.error && state.items.isNotEmpty)
                        AppButton(label: l.inviteLoadFailed, variant: AppButtonVariant.text, onPressed: refresh),
                      Expanded(
                        child: AppDataTable<UserInvitation>(
                          rows: page,
                          rowKey: (item) => item.uuid,
                          columns: [
                            AppDataColumn(id: 'name', label: l.user_name, value: (item) => item.name, width: double.nan, required: true),
                            AppDataColumn(id: 'email', label: l.user_email, value: (item) => item.email, width: 240, textDirection: TextDirection.ltr),
                            AppDataColumn(id: 'role', label: l.user_role, value: (item) => _role(context, item)),
                            AppDataColumn(id: 'status', label: l.common_status, value: (item) => _status(item, l),
                              cellBuilder: (_, item) => AppStatusBadge(label: _status(item, l), tone: _tone(item), icon: _icon(item))),
                            AppDataColumn(id: 'date', label: l.inviteDate, value: (item) => _date(item.createdAt), width: 160),
                          ],
                          query: current,
                          totalCount: rows.length,
                          onQueryChanged: filter.change,
                          labels: _labels(s, l),
                          mobileItemBuilder: _card,
                          compactLayout: !desktop,
                          compactItemSpacing: AppSpacing.xs,
                          onRowTap: (item) => _details(context, item),
                          isInitialLoading: state.loading && state.items.isEmpty,
                          isRefreshing: state.loading && state.items.isNotEmpty,
                          error: state.error && state.items.isEmpty ? StateError('invitation_load_failed') : null,
                          onRetry: refresh,
                          onClearQuery: () => filter.change(const AppTableQuery()),
                          toolbarFooter: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: controls,
                          ),
                          inlineCompactSearchActions: true,
                          searchTrailing: desktop ? null : refreshAction,
                          toolbarActions: desktop ? [refreshAction] : const [],
                          compactFooterBuilder: (context, query, total) {
                            if (total == 0) return const SizedBox.shrink();
                            final pages = AppTablePagination.totalPages(total, query.pageSize);
                            final rtl = Directionality.of(context) == TextDirection.rtl;
                            return Row(
                              children: [
                                Expanded(child: Text('$total ${s.t('invitations', 'دعوت', 'بلنې')}', style: Theme.of(context).textTheme.labelSmall)),
                                if (total > 10)
                                  PopupMenuButton<int>(
                                    tooltip: s.t('Rows per page', 'ردیف‌ها در صفحه', 'په پاڼه کې کتارونه'),
                                    initialValue: query.pageSize,
                                    onSelected: (size) => filter.change(query.withPageSize(size, total)),
                                    itemBuilder: (_) => [
                                      for (final size in [10, 20, 50, 100])
                                        PopupMenuItem(value: size, child: Text('$size')),
                                    ],
                                    child: SizedBox(height: AppTouchTarget.minimum,
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [Text('${query.pageSize}'), const Icon(Icons.arrow_drop_down, size: 18)])),
                                  ),
                                if (pages > 1) ...[
                                  AppIconButton(icon: rtl ? Icons.chevron_right : Icons.chevron_left,
                                    tooltip: s.t('Previous page', 'صفحه قبلی', 'مخکینۍ پاڼه'),
                                    onPressed: query.page <= 1 ? null : () => filter.change(query.copyWith(page: query.page - 1))),
                                  Text('${query.page}/$pages'),
                                  AppIconButton(icon: rtl ? Icons.chevron_left : Icons.chevron_right,
                                    tooltip: s.t('Next page', 'صفحه بعدی', 'بله پاڼه'),
                                    onPressed: query.page >= pages ? null : () => filter.change(query.copyWith(page: query.page + 1))),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                      if (state.nextOffset != null && !state.loading && !state.error)
                        AppButton(label: l.sessionMore, variant: AppButtonVariant.text, onPressed: cubit.more),
                    ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateInvitationDialog extends StatefulWidget {
  const _CreateInvitationDialog();

  @override
  State<_CreateInvitationDialog> createState() =>
      _CreateInvitationDialogState();
}

class _CreateInvitationDialogState extends State<_CreateInvitationDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _roleUuid;
  String? _partyUuid;
  String? _branchUuid;
  TenantManager get _auth => sl<TenantManager>();
  bool get _chooseBranch =>
      _auth.hasAdditionalBranches && _auth.can('branch.switch');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false) || _roleUuid == null) return;
    final result = await context.read<UserInvitationsCubit>().create(
      name: _name.text,
      email: _email.text,
      roleUuid: _roleUuid!,
      partyUuid: _partyUuid,
      branchUuid: _chooseBranch ? _branchUuid ?? _auth.branch?.syncUuid : null,
    );
    if (result != null && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocBuilder<UserInvitationsCubit, UserInvitationsState>(
      builder: (context, state) => AppDialog(
        title: l.inviteNew,
        content: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l.user_name,
                  controller: _name,
                  required: true,
                  validator: (value) => value?.trim().isEmpty ?? true
                      ? l.inviteNameRequired
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l.user_email,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  required: true,
                  validator: (value) =>
                      RegExp(
                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                      ).hasMatch(value?.trim() ?? '')
                      ? null
                      : l.recoveryInvalidEmail,
                ),
                const SizedBox(height: AppSpacing.md),
                AppDropdown<String>(
                  label: l.user_role,
                  required: true,
                  value: _roleUuid,
                  items: [
                    for (final role in state.roles)
                      AppSelectItem(
                        value: role.uuid,
                        label: role.name == 'finance' || role.name == 'employee'
                            ? userRoleLabel(
                                role.name,
                                Localizations.localeOf(context).languageCode,
                              )
                            : role.displayName.isNotEmpty
                            ? role.displayName
                            : role.name,
                      ),
                  ],
                  validator: (value) =>
                      value == null ? l.inviteRoleRequired : null,
                  onChanged: (value) => setState(() => _roleUuid = value),
                ),
                if (_chooseBranch) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppDropdown<String>(
                    label: l.branchLabel,
                    value: _branchUuid ?? _auth.branch?.syncUuid,
                    items: [
                      for (final branch in _auth.activeBranches)
                        AppSelectItem(
                          value: branch.syncUuid,
                          label: branchName(
                            l,
                            branch.branchName,
                            isMain: branch.isMain,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _branchUuid = value),
                  ),
                ],
                if (state.parties.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppDropdown<String>(
                    label: l.inviteParty,
                    value: _partyUuid ?? '',
                    items: [
                      AppSelectItem(value: '', label: l.inviteNoParty),
                      for (final party in state.parties)
                        AppSelectItem(value: party.uuid, label: party.name),
                    ],
                    onChanged: (value) => setState(() => _partyUuid = value),
                  ),
                ],
                if (state.actionError) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l.inviteActionFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          AppButton(
            label: l.sessionCancel,
            variant: AppButtonVariant.text,
            onPressed: state.busy ? null : () => Navigator.of(context).pop(),
          ),
          AppButton(
            label: l.inviteSend,
            loading: state.busy,
            onPressed: state.busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
