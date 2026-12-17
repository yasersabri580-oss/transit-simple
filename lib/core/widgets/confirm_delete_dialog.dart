import 'package:flutter/material.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/core/widgets/compound/app_dialogs.dart';
import 'package:transit/core/widgets/primitives/app_button.dart';

/// Displays a confirmation dialog before performing a destructive action.
///
/// Returns `true` when the user confirms, `false` / `null` when cancelled.
class ConfirmDeleteDialog extends StatelessWidget {
  const ConfirmDeleteDialog({super.key, this.message});

  final String? message;

  /// Convenience method to push the dialog and await the result.
  static Future<bool> show(BuildContext context, {String? message}) async {
    final l10n = context.l10n;
    return AppDialogs.destructive(
      context,
      title: l10n.cat_confirmDelete,
      message: message ?? l10n.cat_confirmDeleteMessage,
      cancelLabel: l10n.cat_cancel,
      destructiveLabel: l10n.cat_delete,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppDialog(
      title: l10n.cat_confirmDelete,
      icon: Icons.warning_amber_rounded,
      content: Text(message ?? l10n.cat_confirmDeleteMessage),
      actions: [
        AppButton(
          label: l10n.cat_cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: l10n.cat_delete,
          variant: AppButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
