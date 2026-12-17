// ── Add / edit dialog ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/role_permissions_controller.dart';

class RoleFormDialog extends StatefulWidget {
  final RolesL10n l10n;
  final bool isEdit;
  final bool lockName;
  final String? initialName;
  final String? initialDisplayName;
  final String? initialDescription;

  /// Normalised names of the OTHER roles (for the duplicate check).
  final Set<String> takenNames;

  const RoleFormDialog({
    super.key,
    required this.l10n,
    required this.takenNames,
    this.isEdit = false,
    this.lockName = false,
    this.initialName,
    this.initialDisplayName,
    this.initialDescription,
  });

  @override
  State<RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<RoleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  late final TextEditingController _display = TextEditingController(
    text: widget.initialDisplayName,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.initialDescription,
  );

  @override
  void dispose() {
    _name.dispose();
    _display.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final display = _display.text.trim();
    final description = _description.text.trim();
    Navigator.pop(context, (
      name: _name.text.trim(),
      displayName: display.isEmpty ? null : display,
      description: description.isEmpty ? null : description,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return Directionality(
      textDirection: l10n.textDirection,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.isEdit ? l10n.editRole : l10n.addRole),
        content: SizedBox(
          width: 380,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  readOnly: widget.lockName,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.roleName),
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return l10n.fieldRequired;
                    if (widget.takenNames.contains(normalizeSearch(value))) {
                      return l10n.roleNameTaken;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _display,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.roleDisplayName),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.roleDescription,
                    hintText: l10n.roleDescriptionHint,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _submit,
            child: Text(widget.isEdit ? l10n.save : l10n.actionLabel('create')),
          ),
        ],
      ),
    );
  }
}
