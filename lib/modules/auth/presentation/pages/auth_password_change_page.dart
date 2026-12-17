import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/auth/presentation/cubit/auth_password_change_cubit.dart';
import 'package:transit/modules/auth/presentation/widgets/sign_out_service.dart';

class AuthPasswordChangePage extends StatefulWidget {
  const AuthPasswordChangePage({super.key});

  @override
  State<AuthPasswordChangePage> createState() => _AuthPasswordChangePageState();
}

class _AuthPasswordChangePageState extends State<AuthPasswordChangePage> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit(AuthPasswordChangeState state) {
    if (!(_form.currentState?.validate() ?? false)) return;
    final cubit = context.read<AuthPasswordChangeCubit>();
    if (state.codeSent) {
      cubit.change(_current.text, _code.text, _password.text);
    } else {
      cubit.sendCode(_current.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocListener<AuthPasswordChangeCubit, AuthPasswordChangeState>(
      listenWhen: (previous, next) =>
          previous.status != AuthPasswordChangeStatus.changed &&
          next.status == AuthPasswordChangeStatus.changed,
      listener: (context, _) => performSignOut(context),
      child: AppPageScaffold(
        appBar: AppBar(title: Text(l.passwordChangeTitle)),
        body: AppResponsiveContent(
          maxWidth: 560,
          child: BlocBuilder<AuthPasswordChangeCubit, AuthPasswordChangeState>(
            builder: (context, state) {
              final busy =
                  state.status == AuthPasswordChangeStatus.sending ||
                  state.status == AuthPasswordChangeStatus.changing;
              return SingleChildScrollView(
                child: AppCard(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.passwordChangeHint,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          label: l.passwordCurrent,
                          controller: _current,
                          obscureText: true,
                          autofillHints: const [AutofillHints.password],
                          validator: (value) => (value?.isEmpty ?? true)
                              ? l.passwordCurrentRequired
                              : null,
                        ),
                        if (state.codeSent) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(l.passwordCodeSent),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: l.passwordCode,
                            controller: _code,
                            keyboardType: TextInputType.number,
                            validator: (value) =>
                                RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')
                                ? null
                                : l.passwordCodeRequired,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: l.recoveryPassword,
                            controller: _password,
                            obscureText: true,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: (value) => (value?.length ?? 0) < 12
                                ? l.recoveryTooShort
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: l.recoveryConfirm,
                            controller: _confirm,
                            obscureText: true,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: (value) => value == _password.text
                                ? null
                                : l.recoveryMismatch,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: state.codeSent
                              ? l.recoverySave
                              : l.passwordSendCode,
                          fullWidth: true,
                          wrapLabel: true,
                          loading: busy,
                          onPressed: busy ? null : () => _submit(state),
                        ),
                        if (state.status ==
                            AuthPasswordChangeStatus.failure) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            state.errorCode == 503
                                ? l.recoveryUnavailable
                                : state.errorCode == 429
                                ? l.passwordWait
                                : state.errorCode == 400
                                ? l.passwordCodeInvalid
                                : state.errorCode == 403
                                ? l.passwordCurrentOrEmailInvalid
                                : l.recoveryFailed,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
