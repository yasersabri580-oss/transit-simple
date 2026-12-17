import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:transit/core/router/app_router.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/auth/presentation/cubit/auth_email_verification_cubit.dart';
import 'package:transit/restart_widget.dart';
import '../widgets/auth_presentation.dart';

class AuthEmailVerificationPage extends StatefulWidget {
  const AuthEmailVerificationPage({super.key});

  @override
  State<AuthEmailVerificationPage> createState() =>
      _AuthEmailVerificationPageState();
}

class _AuthEmailVerificationPageState extends State<AuthEmailVerificationPage> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      context.read<AuthEmailVerificationCubit>().verify(_code.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocListener<AuthEmailVerificationCubit, AuthEmailVerificationState>(
      listenWhen: (previous, next) =>
          previous.status != AuthEmailVerificationStatus.done &&
          next.status == AuthEmailVerificationStatus.done,
      listener: (context, _) {
        context.go(AppRouter.root);
        RestartWidget.restartApp();
      },
      child: AuthPresentation(
          child:
              BlocBuilder<
                AuthEmailVerificationCubit,
                AuthEmailVerificationState
              >(
                builder: (context, state) {
                  final busy = state.status == AuthEmailVerificationStatus.busy;
                  final invalid = state.token.length != 43;
                  return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.mark_email_unread_outlined,
                            size: 36,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            invalid ? l.verifyEmailExpired : l.verifyEmailHint,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (!invalid) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Form(
                              key: _form,
                              child: AppTextField(
                                label: l.passwordCode,
                                controller: _code,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                validator: (value) =>
                                    RegExp(
                                      r'^\d{6}$',
                                    ).hasMatch(value?.trim() ?? '')
                                    ? null
                                    : l.passwordCodeRequired,
                                onSubmitted: (_) => _submit(),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppButton(
                              label: l.verifyEmailContinue,
                              fullWidth: true,
                              loading: busy,
                              onPressed: busy ? null : _submit,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppButton(
                              label: l.verifyEmailResend,
                              variant: AppButtonVariant.text,
                              fullWidth: true,
                              onPressed: busy
                                  ? null
                                  : () => context
                                        .read<AuthEmailVerificationCubit>()
                                        .resend(),
                            ),
                          ],
                          if (state.status ==
                              AuthEmailVerificationStatus.failure) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              state.errorCode == 429
                                  ? l.passwordWait
                                  : state.errorCode == 400
                                  ? l.passwordCodeInvalid
                                  : state.errorCode == 503
                                  ? l.recoveryUnavailable
                                  : l.recoveryFailed,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(
                            label: l.recoveryBack,
                            variant: AppButtonVariant.text,
                            fullWidth: true,
                            onPressed: () => context.go(AppRouter.loginPage),
                          ),
                        ],
                  );
                },
              ),
      ),
    );
  }
}
