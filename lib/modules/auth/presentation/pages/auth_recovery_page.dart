import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:transit/core/router/app_router.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/auth/presentation/cubit/auth_recovery_cubit.dart';
import '../widgets/auth_presentation.dart';

class AuthRecoveryPage extends StatefulWidget {
  const AuthRecoveryPage({super.key, this.token, this.initialEmail});
  final String? token;
  final String? initialEmail;

  @override
  State<AuthRecoveryPage> createState() => _AuthRecoveryPageState();
}

class _AuthRecoveryPageState extends State<AuthRecoveryPage> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail ?? '');
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _hasToken => widget.token?.isNotEmpty ?? false;

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    final cubit = context.read<AuthRecoveryCubit>();
    if (cubit.state.status == AuthRecoveryStatus.sending ||
        cubit.state.status == AuthRecoveryStatus.resetting) return;
    if (_hasToken) {
      cubit.reset(widget.token!, _password.text);
    } else {
      cubit.request(_email.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AuthPresentation(
      child: BlocBuilder<AuthRecoveryCubit, AuthRecoveryState>(
          builder: (context, state) {
            final done =
                state.status == AuthRecoveryStatus.sent ||
                state.status == AuthRecoveryStatus.reset;
            final expired = _hasToken && state.errorCode == 400;
            final busy =
                state.status == AuthRecoveryStatus.sending ||
                state.status == AuthRecoveryStatus.resetting;
            return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      done
                          ? (_hasToken ? l.recoverySuccess : l.recoverySent)
                          : expired
                          ? l.recoveryExpired
                          : _hasToken
                          ? l.recoveryNewPassword
                          : l.recoveryRequest,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      done
                          ? (_hasToken
                                ? l.recoverySuccessHint
                                : l.recoverySentHint)
                          : expired
                          ? l.recoveryExpiredHint
                          : _hasToken
                          ? l.recoveryPasswordHint
                          : l.recoveryRequestHint,
                      textAlign: TextAlign.center,
                    ),
                    if (!done && !expired) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!_hasToken)
                              AppTextField(
                                label: l.recoveryEmail,
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.done,
                                validator: (value) {
                                  final email = value?.trim() ?? '';
                                  return RegExp(
                                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                      ).hasMatch(email)
                                      ? null
                                      : l.recoveryInvalidEmail;
                                },
                                onSubmitted: (_) => _submit(),
                              )
                            else ...[
                              AppTextField(
                                label: l.recoveryPassword,
                                controller: _password,
                                obscureText: true,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                textInputAction: TextInputAction.next,
                                validator: (value) => (value?.length ?? 0) < 12
                                    ? l.recoveryTooShort
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppTextField(
                                label: l.recoveryConfirm,
                                controller: _confirm,
                                obscureText: true,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                textInputAction: TextInputAction.done,
                                validator: (value) => value != _password.text
                                    ? l.recoveryMismatch
                                    : null,
                                onSubmitted: (_) => _submit(),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            AppButton(
                              label: _hasToken
                                  ? l.recoverySave
                                  : l.recoverySend,
                              fullWidth: true,
                              wrapLabel: true,
                              loading: busy,
                              onPressed: busy ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (state.status == AuthRecoveryStatus.failure &&
                        !expired) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        state.errorCode == 503
                            ? l.recoveryUnavailable
                            : state.errorCode == 429
                            ? l.recoveryLimit
                            : l.recoveryFailed,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (expired) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l.recoveryTryAgain,
                        fullWidth: true,
                        onPressed: () => context.go(AppRouter.authRecoveryPage),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: l.recoveryBack,
                      variant: AppButtonVariant.text,
                      fullWidth: true,
                      onPressed: () {
                        if (!_hasToken && context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRouter.loginPage);
                        }
                      },
                    ),
                  ],
            );
          },
      ),
    );
  }
}
