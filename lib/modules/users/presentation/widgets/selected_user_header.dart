import 'user_role_labels.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/modules/users/accessibility/domain/entities/role_entity.dart';
import 'package:transit/modules/users/accessibility/domain/entities/user_role_entity.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/data/model/user_model.dart';

import 'permission_strings.dart';

/// Lightweight role description, so this widget doesn't depend on RoleEntity.
class UserRoleTag {
  /// `RoleEntity.syncUuid`
  final UserRoleEntity userRole;

  /// Display name shown on the chip.
  final RoleEntity role;

  const UserRoleTag({required this.userRole, required this.role});
}

/// Card that says "this user is selected" and lists the roles assigned to
/// them. Put it above the role-name Text in the panel.
///
///  * [assignedRoles]   chips for the roles the user currently has.
///  * [selectedRoleId]  highlights the chip whose permissions the table shows.
///  * [onRoleTap]       tap a chip -> show that role's permissions below.
///  * [availableRoles] + [onRolesChanged]  enable the "Edit roles" button.
///    A dialog with checkboxes opens; on Save, [onRolesChanged] receives the
///    full set of role ids the user should have (you do the saving).
class SelectedUserHeader extends StatelessWidget {
  final UserModel? user;
  final RolesL10n l10n;
  final bool compact;

  final UserRoleTag? assignedRole;
  final String? selectedRoleId;
  final ValueChanged<String>? onRoleTap;

  final List<RoleEntity> availableRoles;
  final ValueChanged<Set<String>>? onRolesChanged;

  const SelectedUserHeader({
    super.key,
    this.user,
    required this.l10n,
    this.compact = false,
    this.assignedRole,
    this.selectedRoleId,
    this.onRoleTap,
    this.availableRoles = const [],
    this.onRolesChanged,
  });

  String _t(String en, String fa, String ps) => switch (l10n.lang) {
    'fa' => fa,
    'ps' => ps,
    _ => en,
  };

  bool get _canEdit => onRolesChanged != null && availableRoles.isNotEmpty;

  bool _allowed(BuildContext context) =>
      user != null &&
      canAccess(context, 'role.assign') &&
      user?.syncUuid != sl<TenantManager>().ownerUserUuid;

  Future<void> _editRoles(BuildContext context) async {
    if (!_allowed(context)) return;
    final current = assignedRole?.userRole.roleSyncUuid;
    final result = await showDialog<RolePickerResult>(
      context: context,
      builder: (_) => _RolePickerDialog(
        l10n: l10n,
        title: _t(
          'Roles for ${user?.name}',
          'نقش‌های ${user?.name}',
          'د ${user?.name} رولونه',
        ),
        roles: availableRoles
            .where((r) => r.name != 'admin' && r.deletedAt == null)
            .toList(),
        initial: current,
        removeLabel: context.l10n.common_remove,
        cancelLabel: _t('Cancel', 'انصراف', 'لغوه'),
        saveLabel: _t('Save', 'ذخیره', 'خوندي کړئ'),
      ),
    );
    if (result == null || !context.mounted || !_allowed(context)) return;
    if (result.roleUuid == current) return;

    if (result.roleUuid == null) {
      context.read<AccessibilityBloc>().add(
        RemoveRoleFromUserEvent(
          UserRoleEntity(
            userSyncUuid: user?.syncUuid ?? '',
            roleSyncUuid: current ?? '',
            tenantId: sl<TenantManager>().tenant!.id,
            syncUuid: assignedRole?.userRole.syncUuid ?? '',
            syncStatus: '',
            syncAction: 'delete',
          ),
        ),
      );
    } else {
      if (current == null) {
        context.read<AccessibilityBloc>().add(
          AssignRoleToUserEvent(
            UserRoleEntity(
              userSyncUuid: user?.syncUuid ?? '',
              roleSyncUuid: result.roleUuid ?? '',
              tenantId: sl<TenantManager>().tenant!.id,
              syncUuid: '',
              syncStatus: 'pending',
              syncAction: 'insert',
            ),
          ),
        );
      } else {
        context.read<AccessibilityBloc>().add(
          UpdateUserRoleEvent(
            UserRoleEntity(
              userSyncUuid: user?.syncUuid ?? '',
              roleSyncUuid: result.roleUuid ?? '',
              tenantId: sl<TenantManager>().tenant!.id,
              syncUuid: assignedRole?.userRole.syncUuid ?? '',
              syncStatus: '',
              syncAction: 'update',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final status = user?.status;
    final isActive = status == 'active';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(name: user?.name ?? '', size: compact ? 40 : 48),
          SizedBox(width: compact ? 12 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Selected user', 'کاربر انتخاب‌شده', 'ټاکل شوی کارن'),
                  style: tt.labelSmall?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: l10n.isRtl ? 0 : 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user?.name ?? "-",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          // negative tracking breaks joined Arabic-script letters
                          letterSpacing: l10n.isRtl ? 0 : -0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(
                      active: isActive,
                      label: userStatusLabel(status, context.l10n),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 14,
                  runSpacing: 2,
                  children: [
                    if (user?.username.isNotEmpty ?? false)
                      _Meta(
                        icon: Icons.alternate_email_rounded,
                        text: user?.username ?? "-",
                      ),
                    if (user?.email.isNotEmpty ?? false)
                      _Meta(
                        icon: Icons.mail_outline_rounded,
                        text: user?.email ?? "-",
                      ),
                  ],
                ),
                SizedBox(height: compact ? 10 : 12),
                Row(
                  children: [
                    Text(
                      _t('Roles', 'نقش‌ها', 'رولونه'),
                      style: tt.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    if (_canEdit && _allowed(context))
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => _editRoles(context),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: Text(
                          _t('Edit roles', 'ویرایش نقش‌ها', 'رولونه سمول'),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (assignedRole == null || user?.role.isEmpty == true)
                  Text(
                    _t(
                      'No roles assigned',
                      'هیچ نقشی اختصاص داده نشده',
                      'هیڅ رول نه دی ټاکل شوی',
                    ),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (assignedRole != null)
                        ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.shield_outlined, size: 16),
                          label: Text(userDisplayRole(assignedRole!.role.name, assignedRole!.role.displayName, l10n.lang)),
                          selected:
                              assignedRole!.userRole.roleSyncUuid ==
                              selectedRoleId,
                          onSelected: null,
                          // /* onRoleTap == null
                          //     ? null
                          //     : (_) => onRoleTap!(assignedRole!.userRole.roleSyncUuid) */
                        ),
                      if (assignedRole == null && user?.role.isEmpty == false)
                        ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.shield_outlined, size: 16),
                          label: Text(userDisplayRole(user?.role ?? '', null, l10n.lang)),
                          selected: false,
                          onSelected: null,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small pieces ─────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  final String name;
  final double size;

  const _Avatar({required this.name, required this.size});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : String.fromCharCode(trimmed.runes.first).toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w800,
          color: cs.primary,
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool active;
  final String label;

  const _StatusPill({required this.active, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = active ? Colors.green.shade600 : cs.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Username / email are Latin text: force LTR so punctuation doesn't flip
/// inside an RTL layout.
class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: cs.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class RolePickerResult {
  final String? roleUuid; // null = remove the role
  const RolePickerResult(this.roleUuid);
}

class _RolePickerDialog extends StatefulWidget {
  final RolesL10n l10n;
  final String title;
  final List<RoleEntity> roles;
  final String? initial;
  final String cancelLabel;
  final String saveLabel;
  final String removeLabel;

  const _RolePickerDialog({
    required this.l10n,
    required this.title,
    required this.roles,
    required this.initial,
    required this.cancelLabel,
    required this.saveLabel,
    required this.removeLabel,
  });

  @override
  State<_RolePickerDialog> createState() => _RolePickerDialogState();
}

class _RolePickerDialogState extends State<_RolePickerDialog> {
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initial;
  }

  // Any difference counts, including going from a role to none
  bool get _hasChanged => _selectedRole != widget.initial;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final r in widget.roles)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(userDisplayRole(r.name, r.displayName, widget.l10n.lang)),
                value: _selectedRole == r.syncUuid,
                onChanged: (v) => setState(() {
                  _selectedRole = (v ?? false) ? r.syncUuid : null;
                }),
              ),
          ],
        ),
      ),
      actions: [
        // Only show remove if there is a role to remove
        if (widget.initial != null)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () =>
                Navigator.of(context).pop(const RolePickerResult(null)),
            child: Text(widget.removeLabel),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(), // cancel -> null
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: _hasChanged
              ? () => Navigator.of(context).pop(RolePickerResult(_selectedRole))
              : null,
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}
