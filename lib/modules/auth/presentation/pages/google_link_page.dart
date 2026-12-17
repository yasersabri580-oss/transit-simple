import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/auth/presentation/cubit/google_link_cubit.dart';

class GoogleLinkPage extends StatefulWidget {
  const GoogleLinkPage({super.key});

  @override
  State<GoogleLinkPage> createState() => _GoogleLinkPageState();
}

class _GoogleLinkPageState extends State<GoogleLinkPage> {
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _password.addListener(_passwordChanged);
  }

  void _passwordChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _password.removeListener(_passwordChanged);
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AppPageScaffold(
      appBar: AppBar(title: Text(l.authGoogleAccount)),
      body: AppResponsiveContent(
        maxWidth: 560,
        child: BlocBuilder<GoogleLinkCubit, GoogleLinkState>(
          builder: (context, state) => SingleChildScrollView(
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/icon/icon.png',
                    width: 48,
                    height: 48,
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    state.linked ? l.authGoogleLinked : l.authGoogleUnlinked,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: l.passwordCurrent,
                    controller: _password,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: !state.loading,
                  ),
                  if (state.error) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _failureMessage(l, state.failure),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: state.linked
                        ? l.authGoogleDisconnect
                        : l.authGoogleConnect,
                    loading: state.loading,
                    onPressed: state.loading || _password.text.isEmpty
                        ? null
                        : () async {
                            final cubit = context.read<GoogleLinkCubit>();
                            if (state.linked) {
                              await cubit.unlink(_password.text);
                            } else {
                              await cubit.link(_password.text);
                            }
                            if (mounted && !cubit.state.error) {
                              _password.clear();
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _failureMessage(AppLocalizations l, GoogleLinkFailure? failure) =>
      switch (failure) {
        GoogleLinkFailure.password => l.authGooglePasswordInvalid,
        GoogleLinkFailure.unavailable => l.authGoogleUnavailable,
        GoogleLinkFailure.emailUnavailable => l.authGoogleEmailUnavailable,
        GoogleLinkFailure.account => l.authGoogleAccountDenied,
        GoogleLinkFailure.alreadyLinked => l.authGoogleAlreadyLinked,
        GoogleLinkFailure.googleSignIn => l.authGoogleSignInFailed,
        GoogleLinkFailure.network => l.authGoogleNetworkFailed,
        _ => l.authGoogleFailed,
      };
}
