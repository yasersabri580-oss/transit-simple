import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/di/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/widgets/user_form_widget.dart';

class RoleUserCount {
  final String roleName;
  final int userCount;
  const RoleUserCount({required this.roleName, required this.userCount});
}

enum UserInspectorAction {
  edit,
  deactivate,
  resetPassword,
  transferBranch,
  revokeSessions,
  delete,
}

class UserInspectorBody extends StatelessWidget {
  final UserModel? selectedUser;
  final ValueChanged<UserInspectorAction>? onUserAction;

  const UserInspectorBody({
    super.key,
    required this.selectedUser,
    this.onUserAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = RolesL10n(l10n.localeName);
    final user = selectedUser;
    if (user == null) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;
      final cardColor = isDark ? const Color(0xFF1C1C1E) : Colors.white;

      return Directionality(
        textDirection: Directionality.of(context),
        child: ColoredBox(
          color: isDark ? Colors.black : const Color(0xFFF2F2F7),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person_search_outlined,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  labels.selectUser,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  labels.userDetailsHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return _UserInspector(user: user, onAction: onUserAction);
  }
}

class _UserInspector extends StatelessWidget {
  final UserModel user;
  final ValueChanged<UserInspectorAction>? onAction;

  const _UserInspector({required this.user, this.onAction});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '؟';
    final first = parts.first[0];
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final l10n = AppLocalizations.of(context)!;
    final labels = RolesL10n(l10n.localeName);
    final isActive = user.status == 'active';

    return ColoredBox(
      color: isDark ? Colors.black : const Color(0xFFF2F2F7),
      child: Column(
        children: [
          // ── Panel header ──────────────────────────────────────────
          Container(
            color: cardColor,
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
            child: Row(
              children: [
                const SizedBox(width: 8),
                Icon(
                  Icons.manage_accounts_outlined,
                  size: 18,
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.user_details,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<UserInspectorAction>(
                  icon: Icon(Icons.more_vert, color: colors.onSurfaceVariant),
                  onSelected: onAction,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: UserInspectorAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: l10n.cat_edit,
                      ),
                    ),
                    PopupMenuItem(
                      value: UserInspectorAction.deactivate,
                      child: _MenuRow(
                        icon: Icons.block_outlined,
                        label: labels.actionLabel('deactivate'),
                      ),
                    ),
                    if (user.role != 'admin' &&
                        canAccess(context, 'user.password.reset'))
                      PopupMenuItem(
                        value: UserInspectorAction.resetPassword,
                        child: _MenuRow(
                          icon: Icons.lock_reset_outlined,
                          label: AppLocalizations.of(context)!.adminResetSend,
                        ),
                      ),
                    if (canAccess(context, 'user.branch.transfer') &&
                        sl.isRegistered<TenantManager>() &&
                        sl<TenantManager>().hasAdditionalBranches)
                      PopupMenuItem(
                        value: UserInspectorAction.transferBranch,
                        child: _MenuRow(
                          icon: Icons.swap_horiz,
                          label: AppLocalizations.of(
                            context,
                          )!.branchTransferUser,
                        ),
                      ),
                    PopupMenuItem(
                      value: UserInspectorAction.revokeSessions,
                      child: _MenuRow(
                        icon: Icons.logout_outlined,
                        label: l10n.sessionTerminateUser,
                      ),
                    ),
                    PopupMenuItem(
                      value: UserInspectorAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline,
                        label: l10n.cat_delete,
                        color: colors.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant.withOpacity(0.5)),

          // ── Scrollable body ───────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
              children: [
                // Identity card
                _IdentityCard(
                  user: user,
                  cardColor: cardColor,
                  isDark: isDark,
                  isActive: isActive,
                  initials: _initials(user.name),
                ),
                const SizedBox(height: 12),

                // Info sections
                _InfoSection(
                  cardColor: cardColor,
                  isDark: isDark,
                  icon: Icons.badge_outlined,
                  label: l10n.sync_info,
                  fields: [
                    _FieldData(l10n.user_userName, user.username),
                    _FieldData(l10n.user_email, user.email),
                  ],
                ),
                const SizedBox(height: 10),
                _InfoSection(
                  cardColor: cardColor,
                  isDark: isDark,
                  icon: Icons.shield_outlined,
                  label: labels.accessHeader,
                  fields: [
                    _FieldData(l10n.user_role, userDisplayRole(user.role, null, l10n.localeName)),
                    _FieldData(labels.permissions, '—'),
                  ],
                ),
                const SizedBox(height: 10),
                _InfoSection(
                  cardColor: cardColor,
                  isDark: isDark,
                  icon: Icons.history_outlined,
                  label: l10n.sync_activity,
                  fields: [
                    _FieldData(l10n.sessionSignedIn, '—'),
                    _FieldData(l10n.sessionLastActive, '—'),
                  ],
                ),
                const SizedBox(height: 20),

                // Edit button
                FilledButton.icon(
                  onPressed: () {
                    AppBottomSheet.present<void>(
                      context,
                      builder: (_) => BlocProvider.value(
                        value: context.read<UserBloc>(),
                        child: UserFormWidget(
                          user: user,
                          tenantId: 68,
                          autoStartTutorial: false,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(AppLocalizations.of(context)!.user_edit),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Identity card ────────────────────────────────────────────────────────

class _IdentityCard extends StatelessWidget {
  final UserModel user;
  final Color cardColor;
  final bool isDark;
  final bool isActive;
  final String initials;

  const _IdentityCard({
    required this.user,
    required this.cardColor,
    required this.isDark,
    required this.isActive,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Gradient avatar
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.tertiary],
              ),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${user.username}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                _StatusPill(isActive: isActive, status: user.status),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status pill ──────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final bool isActive;
  final String? status;

  const _StatusPill({required this.isActive, this.status});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bgColor = isActive
        ? colors.tertiaryContainer
        : colors.surfaceContainerHigh;
    final fgColor = isActive
        ? colors.onTertiaryContainer
        : colors.onSurfaceVariant;
    final dotColor = isActive ? colors.tertiary : colors.outline;
    final label = userStatusLabel(status, AppLocalizations.of(context)!);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Info section (card + rows with dividers) ─────────────────────────────

class _FieldData {
  final String label;
  final String value;
  const _FieldData(this.label, this.value);
}

class _InfoSection extends StatelessWidget {
  final Color cardColor;
  final bool isDark;
  final IconData icon;
  final String label;
  final List<_FieldData> fields;

  const _InfoSection({
    required this.cardColor,
    required this.isDark,
    required this.icon,
    required this.label,
    required this.fields,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.28 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 13, color: colors.primary),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant.withOpacity(0.5)),

          // Field rows
          ...List.generate(fields.length, (i) {
            final f = fields[i];
            final isLast = i == fields.length - 1;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          f.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          f.value,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Divider(
                    height: 1,
                    indent: 14,
                    endIndent: 14,
                    color: colors.outlineVariant.withOpacity(0.35),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ─── Menu row ─────────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _MenuRow({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}
