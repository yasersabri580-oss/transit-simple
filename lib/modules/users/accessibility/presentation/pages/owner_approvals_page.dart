import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/network/dio_client.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/modules/users/presentation/widgets/permission_models.dart';

class OwnerApprovalsState {
  const OwnerApprovalsState({
    this.rows = const [],
    this.loading = false,
    this.error = false,
    this.busy,
  });
  final List<Map<String, dynamic>> rows;
  final bool loading, error;
  final String? busy;
}

class OwnerApprovalsCubit extends Cubit<OwnerApprovalsState> {
  OwnerApprovalsCubit(this.client, this.auth)
    : super(const OwnerApprovalsState()) {
    _lastScope = _scope;
    auth.addListener(_identityChanged);
  }
  Object? _lastScope;
  Object get _scope => (
    auth.token,
    auth.tenant?.id,
    auth.branch?.syncUuid,
    auth.currentUser?.syncUuid,
  );
  void _identityChanged() {
    if (_lastScope == _scope || isClosed) return;
    _lastScope = _scope;
    emit(const OwnerApprovalsState());
    if (auth.isOwner) unawaited(load());
  }

  @override
  Future<void> close() {
    auth.removeListener(_identityChanged);
    return super.close();
  }

  final DioClient client;
  final TenantManager auth;
  Future<void> load() async {
    final scope = _scope;
    if (!auth.isOwner) {
      emit(const OwnerApprovalsState(error: true));
      return;
    }
    emit(OwnerApprovalsState(rows: state.rows, loading: true));
    try {
      final result = await client.dio.get('/pending-permission-operations');
      final rows = ((result.data as Map)['data'] as List)
          .map((v) => Map<String, dynamic>.from(v as Map))
          .toList();
      if (!isClosed && _scope == scope && auth.isOwner) {
        emit(OwnerApprovalsState(rows: rows));
      }
    } catch (_) {
      if (!isClosed && _scope == scope) {
        emit(OwnerApprovalsState(rows: state.rows, error: true));
      }
    }
  }

  Future<void> review(String uuid, bool approve, String reason) async {
    final scope = _scope;
    if (!auth.isOwner || state.busy != null) return;
    emit(OwnerApprovalsState(rows: state.rows, busy: uuid));
    try {
      await client.dio.post(
        '/pending-permission-operations/$uuid/${approve ? 'approve' : 'reject'}',
        data: {'reason': reason},
      );
      if (!isClosed && _scope == scope) await load();
    } on DioException {
      if (!isClosed && _scope == scope) {
        emit(OwnerApprovalsState(rows: state.rows, error: true));
      }
    }
  }
}

class OwnerApprovalsPage extends StatelessWidget {
  const OwnerApprovalsPage({super.key});
  @override
  Widget build(BuildContext context) => PermissionDestination(
    permission: 'approval.view',
    child: BlocProvider(
      create: (_) => OwnerApprovalsCubit(sl(), sl())..load(),
      child: const _ApprovalsView(),
    ),
  );
}

class _ApprovalsView extends StatelessWidget {
  const _ApprovalsView();
  String t(BuildContext c, String en, String fa, String ps) {
    final l = Localizations.localeOf(c).languageCode;
    return l == 'en'
        ? en
        : (l == 'ps' || l == 'pa')
        ? ps
        : fa;
  }

  String status(BuildContext c, String value) => switch (value) {
    'approved' => t(c, 'Approved', 'تأیید شده', 'منل شوی'),
    'rejected' => t(c, 'Rejected', 'رد شده', 'رد شوی'),
    'conflict' => t(
      c,
      'Needs review: records changed',
      'نیاز به بررسی: اطلاعات تغییر کرده',
      'بیاکتنه: معلومات بدل شوي',
    ),
    'cancelled' => t(c, 'Cancelled', 'لغو شده', 'لغوه شوی'),
    _ => t(
      c,
      'Pending owner approval',
      'در انتظار تأیید مالک',
      'د مالک تایید ته په تمه',
    ),
  };
  String category(BuildContext c, String name) => switch (name) {
    'shipments' => t(c, 'Shipment', 'بار', 'بار'),
    'trips' => t(c, 'Trip', 'سفر', 'سفر'),
    'journals' => t(c, 'Financial operation', 'عملیات مالی', 'مالي عملیات'),
    'vehicles' => t(c, 'Vehicle', 'موتر', 'موټر'),
    'parties' => t(c, 'Party', 'شخص', 'شخص'),
    'documents' => t(c, 'Document', 'سند', 'سند'),
    _ => t(c, 'Operational request', 'درخواست عملیاتی', 'عملیاتي غوښتنه'),
  };
  Future<void> review(
    BuildContext c,
    Map<String, dynamic> row,
    bool approve,
  ) async {
    if (!canAccess(c, approve ? 'approval.approve' : 'approval.reject')) return;
    final reason = TextEditingController();
    final accepted = await showDialog<bool>(
      context: c,
      builder: (dialog) => AppDialog(
        title: t(
          c,
          approve ? 'Approve operation' : 'Reject operation',
          approve ? 'تأیید عملیات' : 'رد عملیات',
          approve ? 'عملیات تاییدول' : 'عملیات ردول',
        ),
        content: TextField(
          controller: reason,
          maxLength: 1000,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: t(c, 'Review reason', 'دلیل بررسی', 'د بیاکتنې دلیل'),
          ),
        ),
        actions: [
          AppButton(
            label: t(c, 'Cancel', 'لغو', 'لغوه'),
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.pop(dialog, false),
          ),
          AppButton(
            label: t(c, 'Confirm', 'تأیید', 'تایید'),
            onPressed: () => Navigator.pop(dialog, true),
          ),
        ],
      ),
    );
    final text = reason.text.trim();
    reason.dispose();
    if (accepted == true &&
        c.mounted &&
        canAccess(c, approve ? 'approval.approve' : 'approval.reject')) {
      await c.read<OwnerApprovalsCubit>().review(
        row['request_uuid'] as String,
        approve,
        text,
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OwnerApprovalsCubit, OwnerApprovalsState>(
    builder: (c, state) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t(c, 'Owner approvals', 'تأییدهای مالک', 'د مالک تاییدونه'),
                  style: Theme.of(c).textTheme.titleLarge,
                ),
              ),
              AppIconButton(
                icon: Icons.refresh,
                tooltip: t(c, 'Refresh', 'تازه‌سازی', 'تازه کول'),
                onPressed: state.loading
                    ? null
                    : () => c.read<OwnerApprovalsCubit>().load(),
              ),
            ],
          ),
        ),
        if (state.loading) const LinearProgressIndicator(),
        if (state.error)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              t(
                c,
                'Could not complete the request. Refresh and check its status.',
                'درخواست انجام نشد؛ تازه‌سازی کرده و وضعیت آن را بررسی کنید.',
                'غوښتنه بشپړه نه شوه؛ حالت تازه او وګورئ.',
              ),
            ),
          ),
        Expanded(
          child: state.rows.isEmpty && !state.loading
              ? AppEmptyState(
                  icon: Icons.fact_check_outlined,
                  title: t(
                    c,
                    'No requests',
                    'درخواستی وجود ندارد',
                    'غوښتنې نشته',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  itemCount: state.rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (c, index) {
                    final row = state.rows[index],
                        payload = row['original_payload'] as Map? ?? const {};
                    final proposed = payload['document'] is Map
                        ? payload['document'] as Map
                        : payload;
                    final name =
                        payload['shipment_no'] ??
                        payload['trip_no'] ??
                        payload['vehicle_no'] ??
                        payload['name'] ??
                        payload['document_no'] ??
                        proposed['kind'] ??
                        category(c, row['entity_type'] as String);
                    return AppPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${category(c, row['entity_type'] as String)} · $name',
                            style: Theme.of(c).textTheme.titleSmall,
                          ),
                          Text(
                            '${row['originating_user_name'] ?? ''} · ${status(c, row['status'] as String)}',
                          ),
                          Text(
                            '${t(c, 'Requested', 'زمان درخواست', 'د غوښتنې وخت')}: ${row['requested_at']}',
                          ),
                          for (final permission
                              in row['required_permissions'] as List)
                            Text(
                              PermissionItem.from(
                                permission as String,
                              ).getPermissionLabel(
                                Localizations.localeOf(c).languageCode,
                              ),
                            ),
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: Text(
                              t(
                                c,
                                'Proposed changes and audit',
                                'تغییرات پیشنهادی و سابقه بررسی',
                                'وړاندیز شوي بدلونونه او پلټنه',
                              ),
                            ),
                            children: [
                              for (final entry in proposed.entries.where(
                                (e) => ![
                                  'payload',
                                  'payload_hash',
                                  'request_hash',
                                ].contains(e.key),
                              ))
                                if (entry.value is! List &&
                                    entry.value is! Map &&
                                    entry.value != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.xs,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(child: Text('${entry.key}')),
                                        Expanded(
                                          flex: 2,
                                          child: SelectableText(
                                            '${entry.value}',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              if (row['review_reason'] != null)
                                Text(
                                  '${t(c, 'Review reason', 'دلیل بررسی', 'د بیاکتنې دلیل')}: ${row['review_reason']}',
                                ),
                              if (row['reviewed_at'] != null)
                                Text(
                                  '${t(c, 'Reviewed', 'زمان بررسی', 'د بیاکتنې وخت')}: ${row['reviewed_at']}',
                                ),
                            ],
                          ),
                          if (row['status'] == 'pending')
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    label: t(c, 'Approve', 'تأیید', 'تایید'),
                                    onPressed: state.busy != null
                                        ? null
                                        : permissionAction(
                                            c,
                                            'approval.approve',
                                            () => review(c, row, true),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: AppButton(
                                    label: t(c, 'Reject', 'رد', 'ردول'),
                                    variant: AppButtonVariant.secondary,
                                    onPressed: state.busy != null
                                        ? null
                                        : permissionAction(
                                            c,
                                            'approval.reject',
                                            () => review(c, row, false),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}
