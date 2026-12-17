import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/sync/bloc/sync_bloc.dart';
import 'package:transit/core/sync/bloc/sync_state.dart';
import 'package:transit/core/sync/sync_manager.dart';

import 'package:transit/l10n/app_localizations.dart';

/// Shows the sign-out dialog and handles the full pre-signout flow.
/// Returns `true` if sign-out completed successfully, `false` otherwise.
Future<bool> showSignOutDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: context.read<SyncBloc>(),
      child: const _SignOutDialog(),
    ),
  );
  return result ?? false;
}

// ── Internal enum for dialog phases ──────────────────────────────────────────

enum _Phase {
  options, // User chooses: sync+backup or just clear
  syncing, // Running scheduleSync + 30 s wait
  backing, // Running BackupModule.triggerManualBackup
  clearing, // Running clearAllData
  done, // Everything completed
  noInternet, // Offline – cannot sign out
  error, // Unexpected failure
}

class _SignOutDialog extends StatefulWidget {
  const _SignOutDialog();

  @override
  State<_SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends State<_SignOutDialog> {
  _Phase _phase = _Phase.options;
  String? _errorMessage;
  bool _hasPending = false; // whether there are unsynced items

  @override
  void initState() {
    super.initState();
    _checkPending();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Future<void> _checkPending() async {
    try {
      final pending = await sl<SyncManager>().hasPendingItems();
      if (mounted) setState(() => _hasPending = pending);
    } catch (_) {}
  }

  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // ── Full sync + backup flow ────────────────────────────────────────────────

  Future<void> _doFullSignOut({required bool withSync}) async {
    // final l = AppLocalizations.of(context)!;

    // 1. Connectivity gate
    setState(() => _phase = _Phase.syncing);
    final online = await _isOnline();
    if (!online) {
      setState(() => _phase = _Phase.noInternet);
      return;
    }

    try {
      // 2. Optional sync step
      if (withSync) {
        setState(() => _phase = _Phase.syncing);
        try {
          sl<SyncManager>().scheduleSync();
        } catch (e) {
          debugPrint('[SignOut] scheduleSync() failed: $e');
        }
        // Wait 30 s for sync to complete (fire-and-forget; we don't block on result)
        await Future.delayed(const Duration(seconds: 15));
      }

      // 3. Backup
      setState(() => _phase = _Phase.backing);

      // Keep each tenant's offline records and pending uploads on this device.
      // performSignOut clears only the active auth session after this dialog.
      setState(() => _phase = _Phase.done);
      await Future.delayed(const Duration(milliseconds: 600));

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _phase = _Phase.error;
        _errorMessage = e.toString();
      });
    }
  }

  // ── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return WillPopScope(
      // Prevent back-button during processing
      onWillPop: () async =>
          _phase == _Phase.options ||
          _phase == _Phase.noInternet ||
          _phase == _Phase.error,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildContent(l, theme),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(AppLocalizations l, ThemeData theme) {
    switch (_phase) {
      case _Phase.options:
        return _OptionsView(
          hasPending: _hasPending,
          onSyncAndSignOut: () => _doFullSignOut(withSync: true),
          onJustSignOut: () => _doFullSignOut(withSync: false),
          onCancel: () => Navigator.of(context).pop(false),
          l: l,
          theme: theme,
        );

      case _Phase.syncing:
        return _ProgressView(
          message: l.signOut_syncingMessage,
          subMessage: l.signOut_syncingSubMessage,
          l: l,
          theme: theme,
        );

      case _Phase.backing:
        return _ProgressView(
          message: l.signOut_backingUpMessage,
          subMessage: l.signOut_backingUpSubMessage,
          l: l,
          theme: theme,
        );

      case _Phase.clearing:
        return _ProgressView(
          message: l.signOut_clearingMessage,
          subMessage: l.signOut_clearingSubMessage,
          l: l,
          theme: theme,
        );

      case _Phase.done:
        return _DoneView(l: l, theme: theme);

      case _Phase.noInternet:
        return _NoInternetView(
          onClose: () => Navigator.of(context).pop(false),
          l: l,
          theme: theme,
        );

      case _Phase.error:
        return _ErrorView(
          message: _errorMessage ?? '',
          onRetry: () => setState(() => _phase = _Phase.options),
          onClose: () => Navigator.of(context).pop(false),
          l: l,
          theme: theme,
        );
    }
  }
}

// ── Sub-views ─────────────────────────────────────────────────────────────────

class _OptionsView extends StatelessWidget {
  const _OptionsView({
    required this.hasPending,
    required this.onSyncAndSignOut,
    required this.onJustSignOut,
    required this.onCancel,
    required this.l,
    required this.theme,
  });

  final bool hasPending;
  final VoidCallback onSyncAndSignOut;
  final VoidCallback onJustSignOut;
  final VoidCallback onCancel;
  final AppLocalizations l;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('options'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Icon + title
        Icon(Icons.logout_rounded, size: 48, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text(
          l.signOut_title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l.signOut_subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),

        // Pending badge
        if (hasPending) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.signOut_pendingWarning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),

        // Option 1: Sync then sign out
        _OptionCard(
          icon: Icons.sync_rounded,
          title: l.signOut_option_syncTitle,
          subtitle: l.signOut_option_syncSubtitle,
          color: theme.colorScheme.primary,
          onTap: onSyncAndSignOut,
          theme: theme,
        ),
        /* 
        const SizedBox(height: 12),

        // Option 2: Just sign out
        _OptionCard(
          icon: Icons.exit_to_app_rounded,
          title: l.signOut_option_skipTitle,
          subtitle: l.signOut_option_skipSubtitle,
          color: theme.colorScheme.secondary,
          onTap: onJustSignOut,
          theme: theme,
        ),
 */
        const SizedBox(height: 16),

        // Cancel
        TextButton(onPressed: onCancel, child: Text(l.signOut_cancel)),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.theme,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.7)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressView extends StatelessWidget {
  const _ProgressView({
    required this.message,
    required this.subMessage,
    required this.l,
    required this.theme,
  });

  final String message;
  final String subMessage;
  final AppLocalizations l;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    // Also listen to SyncBloc to show per-item progress during sync phase
    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, syncState) {
        String? progressLabel;
        double? progressValue;

        if (syncState is SyncInProgressState && syncState.total > 0) {
          progressValue = syncState.current / syncState.total;
          progressLabel =
              '${syncState.entityType} · ${syncState.operation} '
              '(${syncState.current}/${syncState.total})';
        }

        return Column(
          key: ValueKey(message),
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            SizedBox(
              width: 56,
              height: 56,
              child: progressValue != null
                  ? CircularProgressIndicator(value: progressValue)
                  : const CircularProgressIndicator(),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              progressLabel ?? subMessage,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.l, required this.theme});

  final AppLocalizations l;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('done'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 56,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          l.signOut_doneMessage,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _NoInternetView extends StatelessWidget {
  const _NoInternetView({
    required this.onClose,
    required this.l,
    required this.theme,
  });

  final VoidCallback onClose;
  final AppLocalizations l;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('noInternet'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.wifi_off_rounded, size: 56, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text(
          l.signOut_noInternetTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          l.signOut_noInternetMessage,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: onClose,
          icon: const Icon(Icons.close),
          label: Text(l.signOut_cancel),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onClose,
    required this.l,
    required this.theme,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onClose;
  final AppLocalizations l;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('error'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 56,
          color: theme.colorScheme.error,
        ),
        const SizedBox(height: 12),
        Text(
          l.signOut_errorTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          message,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton(onPressed: onClose, child: Text(l.signOut_cancel)),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l.signOut_retry),
            ),
          ],
        ),
      ],
    );
  }
}
