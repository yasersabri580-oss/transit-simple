import 'permission_strings.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/modules/branches/presentation/branch_actions.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'user_role_labels.dart';
import 'dart:convert';
import 'package:transit/modules/users/presentation/bloc/user_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_event.dart';
import 'package:transit/modules/users/presentation/widgets/user_admin_reset_button.dart';

import 'package:uuid/uuid.dart';

class UserFormWidget extends StatefulWidget {
  final UserModel? user;
  final int tenantId;
  final bool autoStartTutorial;

  const UserFormWidget({
    super.key,
    this.user,
    required this.tenantId,
    this.autoStartTutorial = false,
  });

  @override
  State<UserFormWidget> createState() => _UserFormWidgetState();
}

class _UserFormWidgetState extends State<UserFormWidget> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final String _creationUuid;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late String
  _selectedRole; // kept for backward compat with existing UserModel.role
  late String _selectedStatus;
  bool _isSubmitting = false;
  String? _emailDuplicateError;

  final List<String> _roles = ['finance', 'employee'];
  final List<String> _statuses = ['active', 'inactive', 'blocked'];

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _creationUuid = user?.syncUuid ?? const Uuid().v4();
    _emailController = TextEditingController(text: user?.email ?? '');
    _passwordController = TextEditingController();
    _selectedRole = _roles.contains(user?.role) ? user!.role : 'employee';
    _selectedStatus = user?.status ?? 'active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _statusDisplay(String status, AppLocalizations l10n) =>
      userStatusLabel(status, l10n);

  Future<void> _submit() async {
    final l10n = context.l10n;
    final labels = RolesL10n(l10n.localeName);
    if (_isSubmitting ||
        !canAccess(
          context,
          widget.user == null ? 'user.create' : 'user.edit',
        )) {
      return;
    }

    setState(() {
      _emailDuplicateError = null;
    });
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final username =
        widget.user?.username ?? 'usr_${_creationUuid.replaceAll('-', '')}';
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final role =
        widget.user?.role == 'admin' ||
            (widget.user != null && _selectedRole == widget.user!.role)
        ? ''
        : _selectedRole;
    final status = _selectedStatus;

    if (widget.user == null && password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.user_passwordRequired)));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final bloc = context.read<UserBloc>();
      final outcome = bloc.stream.firstWhere(
        (state) =>
            state.mutationType ==
                (widget.user == null
                    ? UserMutationType.create
                    : UserMutationType.update) &&
            {
              UserMutationStatus.success,
              UserMutationStatus.failure,
            }.contains(state.mutationStatus),
      );
      if (widget.user != null) {
        bloc.add(
          UpdateUserEvent(
            syncStatus: 'pending',
            updatePartyLink: false,
            syncUuid: widget.user!.syncUuid!,
            name: name,
            username: username,
            email: email,
            password: null,
            role: role,
            status: status,
          ),
        );
      } else {
        bloc.add(
          CreateUserEvent(
            partyUuid: null,
            name: name,
            username: username,
            email: email,
            password: password,
            role: role,
            status: status,
            syncUuid: _creationUuid,
            syncStatus: 'pending',
            tenantId: widget.tenantId,
          ),
        );
      }
      final result = await outcome;
      if (mounted && result.mutationStatus == UserMutationStatus.success) {
        Navigator.of(context).pop();
      }
    } on DioException catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint(
          '[UserSave] DioException: '
          'type=${error.type}, message=${error.message}, '
          'status=${error.response?.statusCode}, '
          'data=${error.response?.data}, uri=${error.requestOptions.uri}',
        );
        debugPrintStack(
          label: '[UserSave] DioException stack trace',
          stackTrace: stackTrace,
        );
      }
      if (!mounted) return;
      final isConnectionFailure =
          error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isConnectionFailure
                ? labels.userSaveOnline
                : labels.userSaveFailed,
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint(
          '[UserSave] Unexpected error: '
          '${error.runtimeType}: $error',
        );
        debugPrintStack(
          label: '[UserSave] Unexpected error stack trace',
          stackTrace: stackTrace,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(labels.userSaveFailed)),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEdit = widget.user != null;
    final cs = Theme.of(context).colorScheme;

    final desktop = ResponsiveHelper.of(context).isExpanded;
    final fields = <Widget>[
      // Name
      TextFormField(
        controller: _nameController,
        textInputAction: desktop ? TextInputAction.next : null,
        decoration: InputDecoration(
          labelText: l10n.user_name,
          border: const OutlineInputBorder(),
        ),
        validator: (value) => (value == null || value.trim().isEmpty)
            ? '${l10n.user_name} ${l10n.val_required}'
            : null,
      ),
      if (!desktop) const SizedBox(height: 12),
      // Email
      TextFormField(
        controller: _emailController,
        textInputAction: desktop ? TextInputAction.next : null,
        decoration: InputDecoration(
          labelText: l10n.user_email,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '${l10n.user_email} ${l10n.val_required}';
          }
          if (!value.contains('@')) {
            return l10n.val_invalidEmail;
          }
          return _emailDuplicateError;
        },
      ),
      if (!desktop) const SizedBox(height: 12),
      // New staff accounts use invitations; editing never exposes a password.
      if (!isEdit)
        TextFormField(
          controller: _passwordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: l10n.user_password,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '${l10n.user_password} ${l10n.val_required}';
            }
            if (value.isNotEmpty &&
                (utf8.encode(value).length < 12 ||
                    utf8.encode(value).length > 72)) {
              return l10n.auth_passwordTooShort;
            }
            return null;
          },
        ),
      if (!isEdit && !desktop) const SizedBox(height: 12),
      if (widget.user?.role != 'admin')
        DropdownButtonFormField<String>(
          initialValue: _selectedRole,
          isExpanded: desktop,
          decoration: InputDecoration(
            labelText: l10n.user_role,
            border: const OutlineInputBorder(),
          ),
          items: _roles.map((role) {
            return DropdownMenuItem(
              value: role,
              child: Text(
                userRoleLabel(
                  role,
                  Localizations.localeOf(context).languageCode,
                ),
              ),
            );
          }).toList(),
          onChanged: !canAccess(context, 'role.assign')
              ? null
              : (value) => setState(() => _selectedRole = value!),
        ),
      if (!desktop) const SizedBox(height: 12),
      // Status dropdown
      DropdownButtonFormField<String>(
        initialValue: _selectedStatus,
        isExpanded: desktop,
        decoration: InputDecoration(
          labelText: l10n.user_status,
          border: const OutlineInputBorder(),
        ),
        items: _statuses.map((status) {
          return DropdownMenuItem(
            value: status,
            child: Text(_statusDisplay(status, l10n)),
          );
        }).toList(),
        onChanged:
            widget.user?.role == 'admin' ||
                !canAccess(context, 'user.deactivate')
            ? null
            : (value) => setState(() => _selectedStatus = value!),
      ),
    ];

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdit ? l10n.user_edit : l10n.user_add,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              if (desktop)
                AppResponsiveFormLayout(children: fields)
              else
                ...fields,

              if (isEdit &&
                  widget.user?.role != 'admin' &&
                  widget.user?.syncUuid != null) ...[
                const SizedBox(height: 16),
                UserAdminResetButton(userUuid: widget.user!.syncUuid!),
              ],

              if (isEdit &&
                  widget.user?.syncUuid != null &&
                  sl.isRegistered<TenantManager>() &&
                  sl<TenantManager>().hasAdditionalBranches &&
                  canAccess(context, 'user.branch.transfer')) ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.branchTransferUser,
                  icon: Icons.swap_horiz,
                  variant: AppButtonVariant.outline,
                  onPressed: () =>
                      transferBranchUser(context, widget.user!.syncUuid!),
                ),
              ],
              const SizedBox(height: 20),
              Divider(color: cs.outlineVariant.withOpacity(0.5)),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : permissionAction(
                              context,
                              isEdit ? 'user.edit' : 'user.create',
                              _submit,
                            ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.cat_save),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cat_cancel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
