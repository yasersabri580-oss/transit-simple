import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:toast_kit/toast_kit.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/core/router/app_router.dart';
import 'package:transit/core/toast/toast_enums.dart';
import 'package:transit/core/validators/validators.dart';
import 'package:transit/core/widgets/app_tokens.dart';
import 'package:transit/modules/auth/data/google_identity_service.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/modules/auth/domain/usecase/auth_usecase.dart';
import 'package:transit/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:transit/modules/auth/presentation/bloc/auth_event.dart';
import 'package:transit/modules/auth/presentation/bloc/auth_state.dart';
import 'package:transit/restart_widget.dart';
import 'package:transit/modules/portal/presentation/portal_session_cubit.dart';

import '../widgets/auth_presentation.dart';
import '../widgets/auth_text_field.dart';
import 'auth_failure_message.dart';

/// Responsive Transity login with a full-screen asset background.
/// The sign-in card stays accessible on phones, tablets, and desktops.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _preferenceKey = 'login_preferences';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _rememberEmail = false;
  bool _obscurePassword = true;
  bool _preferenceEdited = false;
  bool _portalMode = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadRememberedEmail());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _loadRememberedEmail() async {
    try {
      final metadata = await sl<AppDatabase>().getAppSettingMetadata(
        _preferenceKey,
      );
      if (!mounted || _preferenceEdited || _emailController.text.isNotEmpty) {
        return;
      }
      if (metadata['remember'] == true) {
        setState(() {
          _rememberEmail = true;
          _emailController.text = metadata['email'] as String? ?? '';
        });
      }
    } catch (_) {
      // Preferences are optional; they must never prevent authentication.
    }
  }

  Future<void> _rememberEmailPreference() async {
    if (_rememberEmail) {
      await sl<AppDatabase>().upsertAppSetting(
        key: _preferenceKey,
        metadata: {'remember': true, 'email': _emailController.text.trim()},
      );
    } else {
      await sl<AppDatabase>().deleteAppSetting(_preferenceKey);
    }
  }

  void _submit() {
    if (_portalMode) {
      if (context.read<PortalSessionCubit>().state.busy) return;
      if (!(_formKey.currentState?.validate() ?? false)) return;
      _emailFocus.unfocus();
      _passwordFocus.unfocus();
      unawaited(
        context.read<PortalSessionCubit>().signIn(
          _emailController.text.trim(),
          _passwordController.text,
        ),
      );
      return;
    }
    if (context.read<AuthBloc>().state is AuthLoadingState) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _emailFocus.unfocus();
    _passwordFocus.unfocus();
    context.read<AuthBloc>().add(
      LoginEvent(
        username: _emailController.text.trim(),
        // Password whitespace can be significant: never trim credentials.
        password: _passwordController.text,
      ),
    );
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthLoginSuccessState) {
      unawaited(_completeLogin());
    } else if (state is AuthVerificationRequiredState) {
      _passwordController.clear();
      context.push(AppRouter.authVerificationPage, extra: state.token);
    } else if (state is AuthErrorState) {
      final l10n = context.l10n;
      final error = state.exception;
      final message = error is OfflineLoginFailedException
          ? l10n.auth_offlineLoginFailed
          : error is NoInternetConnectionException
          ? l10n.auth_noInternetConnection
          : error is GoogleIdentityFailure && error.reason == 'offline'
          ? l10n.authGoogleNetworkFailed
          : error is GoogleIdentityFailure && error.reason == 'configuration'
          ? l10n.authGoogleUnavailable
          : error is GoogleIdentityFailure
          ? l10n.authGoogleSignInFailed
          : error is AuthContractFailure && error.stage == 'google_unavailable'
          ? l10n.authGoogleUnavailable
          : error is AuthContractFailure && error.stage == 'google_unlinked'
          ? l10n.authGoogleSignInFailed
          : authFailureMessage(error, l10n.localeName);
      ToastKit.channel(AppToastChannel.auth.name).show(
        ToastEvent.error(
          message: message,
          customVariantName: AppToastVariant.authError.name,
        ),
      );
    }
  }

  Future<void> _completeLogin() async {
    try {
      await _rememberEmailPreference();
    } catch (_) {
      // A successful login must not depend on a remembered-email write.
    }
    if (!mounted) return;
    try {
      await context.read<LanguageCubit>().loadSavedLocale();
    } catch (_) {
      // Restoring an optional locale must not strand an authenticated user.
    }
    if (!mounted) return;

    GoRouter.of(context).go(AppRouter.root);
    // Drop operational providers from a previous authenticated tenant.
    RestartWidget.restartApp();
  }

  String _loginLabel(BuildContext context, String en, String fa, String ps) =>
      switch (Localizations.localeOf(context).languageCode) {
        'fa' => fa,
        'ps' || 'pa' => ps,
        _ => en,
      };

  @override
  Widget build(BuildContext context) {
    final waitingForGoogle = context.watch<AuthBloc>().state is AuthGoogleWaitingState;
    void cancelGoogle() => context.read<AuthBloc>().add(GoogleLoginCancelledEvent());
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(listener: _handleAuthState),
        BlocListener<PortalSessionCubit, PortalSessionState>(
          listener: (context, state) {
            if (state.active) {
              GoRouter.of(context).go(AppRouter.portalPage);
              RestartWidget.restartApp();
            } else if (state.error != null) {
              final message = switch (state.error) {
                'rate_limit' => _loginLabel(
                  context,
                  'Too many login attempts. Try again later.',
                  'تلاش‌های ورود زیاد است. کمی بعد دوباره تلاش کنید.',
                  'د ننوتلو هڅې ډېرې دي. لږ وروسته بیا هڅه وکړئ.',
                ),
                'network_error' => _loginLabel(
                  context,
                  'Cannot reach the server. Check your connection.',
                  'اتصال به سرور ممکن نیست. اینترنت را بررسی کنید.',
                  'له سرور سره اړیکه نشته. خپله اړیکه وګورئ.',
                ),
                'server_error' => _loginLabel(
                  context,
                  'Portal server error. Try again later.',
                  'خطای سرور پورتال. کمی بعد دوباره تلاش کنید.',
                  'د پورټل سرور تېروتنه. لږ وروسته بیا هڅه وکړئ.',
                ),
                'portal_setup_error' => _loginLabel(
                  context,
                  'Login succeeded, but Portal storage could not start on this device.',
                  'ورود موفق بود، اما ذخیره‌سازی پورتال در این دستگاه راه‌اندازی نشد.',
                  'ننوتل بریالي وو، خو د پورټل زېرمه په دې وسیله کې پیل نه شوه.',
                ),
                'account_unavailable' => _loginLabel(
                  context,
                  'This Portal account is unavailable. Ask an administrator to check its status.',
                  'این حساب پورتال در دسترس نیست. از مدیر بخواهید وضعیت آن را بررسی کند.',
                  'دا پورټل حساب نشته. له مدیر څخه یې د حالت کتنه وغواړئ.',
                ),
                _ => _loginLabel(
                  context,
                  'Portal login failed. Check the username, password, and Party account status.',
                  'ورود پورتال ناموفق بود. نام کاربری، رمز عبور و وضعیت حساب طرف را بررسی کنید.',
                  'پورټل ته ننوتل ناکام شول. کارن نوم، پټنوم او د حساب حالت وګورئ.',
                ),
              };
              ToastKit.channel(AppToastChannel.auth.name).show(
                ToastEvent.error(
                  message: message,
                  customVariantName: AppToastVariant.authError.name,
                ),
              );
            }
          },
        ),
      ],
      child: PopScope(
        canPop: !waitingForGoogle,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && waitingForGoogle) cancelGoogle();
        },
        child: CallbackShortcuts(
          bindings: {
            if (waitingForGoogle)
              const SingleActivator(LogicalKeyboardKey.escape): cancelGoogle,
          },
          child: Focus(
            autofocus: true,
            child: AuthPresentation(
              child: _loginCard(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginCard(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final state = context.watch<AuthBloc>().state;
    final busy = state is AuthLoadingState ||
        context.watch<PortalSessionCubit>().state.busy;
    final googleWaiting = state is AuthGoogleWaitingState;
    final compact = !AuthPresentation.usesWideLayout(MediaQuery.sizeOf(context));
    return Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _loginLabel(context, 'Welcome to Transity', 'خوش آمدید به ترانزیتی', 'ترانزیټي ته ښه راغلاست'),
                textAlign: TextAlign.center,
                style: (compact ? text.titleLarge : text.headlineSmall)?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _loginLabel(context, 'Sign in to your account to continue.', 'برای ادامه، وارد حساب کاربری خود شوید.', 'د دوام لپاره خپل حساب ته ننوځئ.'),
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.55,
                ),
              ),
              SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: Text(
                      _loginLabel(context, 'Staff', 'کارمند', 'کارکوونکی'),
                    ),
                    selected: !_portalMode,
                    onSelected: busy ? null : (_) => setState(() {
                      if (!_portalMode) return;
                      _passwordController.clear();
                      _portalMode = false;
                      _emailController.clear();
                    }),
                  ),
                  ChoiceChip(
                    label: Text(
                      _loginLabel(
                        context,
                        'Party Portal',
                        'پورتال طرف حساب',
                        'د حساب لوري پورتال',
                      ),
                    ),
                    selected: _portalMode,
                    onSelected: busy ? null : (_) => setState(() {
                      if (_portalMode) return;
                      _passwordController.clear();
                      _portalMode = true;
                      _emailController.clear();
                    }),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _fieldLabel(
                context,
                _portalMode
                    ? _loginLabel(context, 'Username', 'نام کاربری', 'کارن نوم')
                    : l10n.auth_email,
              ),
              const SizedBox(height: AppSpacing.xs),
              AuthTextField(
                hint: _portalMode
                    ? _loginLabel(
                        context,
                        'Enter username',
                        'نام کاربری را وارد کنید',
                        'کارن نوم ولیکئ',
                      )
                    : l10n.auth_enterEmail,
                prefixIcon: _portalMode
                    ? Icons.person_outline_rounded
                    : Icons.mail_outline_rounded,
                controller: _emailController,
                enabled: !busy,
                focusNode: _emailFocus,
                keyboardType: _portalMode
                    ? TextInputType.text
                    : TextInputType.emailAddress,
                onChanged: (_) => _preferenceEdited = true,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                borderRadius: 13,
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (value) => _portalMode
                    ? RegExp(
                            r'^[A-Za-z][A-Za-z0-9_.-]{2,49}$',
                          ).hasMatch(value?.trim() ?? '')
                          ? null
                          : _loginLabel(
                              context,
                              'Enter a valid username',
                              'نام کاربری معتبر وارد کنید',
                              'سم کارن نوم ولیکئ',
                            )
                    : Validators.email(value, message: l10n.auth_invalidEmail),
              ),
              const SizedBox(height: AppSpacing.md),
              _fieldLabel(context, l10n.auth_password),
              const SizedBox(height: AppSpacing.xs),
              AuthTextField(
                hint: l10n.auth_enterPassword,
                prefixIcon: Icons.lock_outline_rounded,
                controller: _passwordController,
                enabled: !busy,
                focusNode: _passwordFocus,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                borderRadius: 13,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) => value == null || value.isEmpty
                    ? l10n.auth_enterPassword
                    : null,
                suffixIcon: IconButton(
                  tooltip: l10n.auth_password,
                  onPressed: busy ? null : () => setState(() {
                    _obscurePassword = !_obscurePassword;
                  }),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              if (!_portalMode) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _rememberEmail,
                          onChanged: busy ? null : (value) => setState(() {
                            _preferenceEdited = true;
                            _rememberEmail = value ?? false;
                          }),
                        ),
                        Flexible(child: Text(l10n.auth_rememberPassword, style: text.bodySmall)),
                      ],
                    ),
                    TextButton(
                      onPressed: busy ? null : () => context.push(
                        AppRouter.authRecoveryPage,
                        extra: _emailController.text.trim(),
                      ),
                      child: Text(l10n.recoveryForgotPassword),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  final loading = _portalMode
                      ? context.watch<PortalSessionCubit>().state.busy
                      : state is AuthLoadingState;
                  return SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: loading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 150),
                        child: loading && !googleWaiting
                            ? SizedBox(
                                key: const ValueKey('loading'),
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: colors.onPrimary,
                                ),
                              )
                            : Row(
                                key: const ValueKey('action'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _loginLabel(context, 'Sign in', 'ورود به سیستم', 'سیسټم ته ننوتل'),
                                    style: text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: colors.onPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Icon(
                                    Icons.login_rounded,
                                    color: colors.onPrimary,
                                    size: 19,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
              if (!_portalMode) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      child: Text(_loginLabel(context, 'or', 'یا', 'یا')),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (googleWaiting) ...[
                  Text(
                    _loginLabel(
                      context,
                      'Complete sign-in in Google, or cancel to return.',
                      'ورود را در گوگل تکمیل کنید یا برای بازگشت لغو کنید.',
                      'په ګوګل کې ننوتل بشپړ کړئ، یا د بېرته ستنېدو لپاره لغوه کړئ.',
                    ),
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  OutlinedButton.icon(
                    key: const ValueKey('cancel-google-login'),
                    onPressed: () => context.read<AuthBloc>().add(GoogleLoginCancelledEvent()),
                    icon: const Icon(Icons.close),
                    label: Text(_loginLabel(context, 'Cancel Google sign-in', 'لغو ورود با گوگل', 'د ګوګل ننوتل لغوه کړئ')),
                  ),
                ] else
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : () {
                        FocusScope.of(context).unfocus();
                        context.read<AuthBloc>().add(GoogleLoginEvent());
                      },
                      icon: Image.asset(
                        Theme.of(context).brightness == Brightness.dark
                            ? 'assets/images/google_sign_icon_dark.png'
                            : 'assets/images/google_sign_icon_light.png',
                        width: 24,
                        height: 24,
                      ),
                      label: Text(l10n.authGoogleSignIn),
                    ),
                  ),
              ],
            ],
          ),
        ),
    );
  }

  Widget _fieldLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
