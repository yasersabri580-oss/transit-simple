import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:transit/core/permissions/permission_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/core/helper/date_conversion_helper.dart';
import 'package:transit/core/helper/validation.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/router/app_router.dart';
import 'package:transit/core/widgets/confirm_delete_dialog.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_event.dart';
import 'package:transit/modules/users/presentation/bloc/user_state.dart';
import 'package:transit/modules/users/presentation/widgets/user_form_widget.dart';

class MobileUserListWidget extends StatefulWidget {
  final int tenantId;
  final List<UserModel> users;
  final ValueNotifier<bool> notifier;
  const MobileUserListWidget({
    super.key,
    required this.tenantId,
    required this.users,
    required this.notifier,
  });

  @override
  State<MobileUserListWidget> createState() => _MobileUserListWidgetState();
}

class _MobileUserListWidgetState extends State<MobileUserListWidget> {
  int _currentPage = 0;
  final int _rowsPerPage = 10;

  int get _pageCount => (widget.users.length / _rowsPerPage).ceil();

  List<UserModel> get _pageUsers {
    final start = _currentPage * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, widget.users.length);
    return widget.users.sublist(start, end);
  }

  @override
  void didUpdateWidget(covariant MobileUserListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.users != widget.users) {
      setState(() => _currentPage = 0);
    }
  }

  // ── Mobile-only modal forms ─────────────────────────────────────────
  // These all use showModalBottomSheet and are ONLY ever called from the
  // mobile branch of build() below. The desktop branch never calls them —
  // on desktop the same content renders inline via DesktopUserWorkspace.

  void _showForm(
    BuildContext ctx, {
    UserModel? user,
    bool autoStartTutorial = false,
  }) {
    final userUuid = user?.syncUuid;
    if (userUuid == null || userUuid.isEmpty) return;

    /*  showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: ctx.read<UserBloc>(),
        child: UserFormWidget(
          user: user,
          tenantId: widget.tenantId,
          autoStartTutorial: autoStartTutorial,
        ),
      ),
    ); */
    GoRouter.of(ctx).push(AppRouter.userEditMobileLocation(userUuid));
  }

  Future<void> _confirmDelete(BuildContext ctx, UserModel user) async {
    var res = await sl<ValidationDbAction>().canDeleteUser(
      user.id,
      user.username,
    );
    if (!res) return;

    final confirmed = await ConfirmDeleteDialog.show(ctx);
    if (confirmed && ctx.mounted) {
      ctx.read<UserBloc>().add(DeleteUserEvent(syncUuid: user.syncUuid!));
    }
  }

  void _showDetails(BuildContext ctx, UserModel user) {
    widget.notifier.value = true;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserDetailSheet(
        user: user,
        onEdit: () {
          Navigator.of(ctx, rootNavigator: true).pop();
          _showForm(ctx, user: user, autoStartTutorial: true);
        },
        onDelete: () async {
          Navigator.of(ctx, rootNavigator: true).pop();
          await _confirmDelete(ctx, user);
        },
      ),
    );
  }

  Widget _buildMobile(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: widget.users.isEmpty
              ? const _EmptyState()
              : _UserCardGrid(
                  users: _pageUsers,
                  startIndex: _currentPage * _rowsPerPage,
                  onTap: (u) => _showDetails(context, u),
                ),
        ),
        if (_pageCount > 1)
          _PaginationBar(
            currentPage: _currentPage,
            pageCount: _pageCount,
            onPageChanged: (p) => setState(() => _currentPage = p),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        final isLoading = state.loadStatus == UserLoadStatus.loading;

        return Stack(
          children: [
            _buildMobile(context),
            if (isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card grid (mobile / tablet only — desktop uses DesktopUserWorkspace)
// ─────────────────────────────────────────────────────────────────────────────

class _UserCardGrid extends StatelessWidget {
  final List<UserModel> users;
  final int startIndex;
  final void Function(UserModel) onTap;
  const _UserCardGrid({
    required this.users,
    required this.startIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final crossAxisCount = width < 480 ? 1 : 2;

    if (crossAxisCount == 1) {
      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: users.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _UserCard(
            user: users[i],
            index: startIndex + i + 1,
            onTap: onTap,
          ),
        ),
      );
    }

    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 224, // slightly taller to fit the roles button
      ),
      itemCount: users.length,
      itemBuilder: (_, i) =>
          _UserCard(user: users[i], index: startIndex + i + 1, onTap: onTap),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single user card
// ─────────────────────────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  final UserModel user;
  final int index;
  final void Function(UserModel) onTap;
  const _UserCard({
    required this.user,
    required this.index,
    required this.onTap,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF22C55E);
      case 'inactive':
        return const Color(0xFFA855F7);
      case 'suspended':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status, AppLocalizations l10n) =>
      userStatusLabel(status, l10n);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(user.status);

    final cardColor = isDark ? cs.surfaceContainerHigh : Colors.white;
    final borderColor = isDark
        ? cs.outlineVariant.withOpacity(0.35)
        : cs.outlineVariant.withOpacity(0.6);

    return Directionality(
      textDirection: Directionality.of(context),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onTap(user),
          child: Ink(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Header: index + name + status dot ────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#$index',
                          style: tt.labelSmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          user.name,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4, right: 2),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                  Divider(height: 1, color: borderColor),
                  const SizedBox(height: 10),

                  // ── Username ────────────────────────────────────
                  Row(
                    children: [
                      Icon(
                        Icons.alternate_email,
                        size: 14,
                        color: cs.primary.withOpacity(0.75),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${l10n.user_userName}: ',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          user.username,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // ── Email ─────────────────────────────────────────
                  if (user.email.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 14,
                          color: cs.primary.withOpacity(0.75),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${l10n.user_email}: ',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            user.email,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 10),

                  // ── Status + chevron ───────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: statusColor.withOpacity(0.35),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _statusLabel(user.status, l10n),
                          style: tt.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_left_rounded,
                        size: 18,
                        color: cs.onSurfaceVariant.withOpacity(0.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail bottom sheet (mobile only)
// ─────────────────────────────────────────────────────────────────────────────

class _UserDetailSheet extends StatelessWidget {
  final UserModel user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  _UserDetailSheet({
    required this.user,
    required this.onEdit,
    required this.onDelete,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF22C55E);
      case 'inactive':
        return const Color(0xFFA855F7);
      case 'suspended':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status, AppLocalizations l10n) =>
      userStatusLabel(status, l10n);

  String _roleLabel(String role, AppLocalizations l10n) {
    switch (role.toLowerCase()) {
      case 'admin':
      case 'finance':
      case 'employee':
        return userRoleLabel(role.toLowerCase(), l10n.localeName);
      case 'manager':
        return l10n.user_manager;
      case 'user':
        return l10n.user_role_user;
      default:
        return role;
    }
  }

  CalendarType calenderType = CalendarType.gregorian;

  void setCalendarType() {
    switch (sl<TenantManager>().tenant?.dateType) {
      case 'gregorian':
        calenderType = CalendarType.gregorian;
        break;
      case 'hijri':
        calenderType = CalendarType.hijri;
        break;
      default:
        calenderType = CalendarType.shamsiAfg;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    setCalendarType();
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(user.status);
    final sheetBg = isDark ? cs.surfaceContainerHigh : Colors.white;

    final details = <_DetailItem>[
      _DetailItem(
        icon: Icons.alternate_email,
        label: l10n.user_userName,
        value: user.username,
      ),
      _DetailItem(
        icon: Icons.email_outlined,
        label: l10n.user_email,
        value: user.email,
      ),
      _DetailItem(
        icon: Icons.shield_outlined,
        label: l10n.user_role,
        value: _roleLabel(user.role, l10n),
      ),
      if (user.createdAt != null && user.createdAt!.isNotEmpty)
        _DetailItem(
          icon: Icons.calendar_today_outlined,
          label: l10n.user_createdAt,
          value:
              DateTime.tryParse(
                user.createdAt ?? DateTime.now().toIso8601String(),
              )?.formatted(calenderType) ??
              "N/A",
        ),
    ];

    return Directionality(
      textDirection: Directionality.of(context),
      child: Container(
        margin: const EdgeInsets.only(top: 60),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Drag handle ───────────────────────────────────────
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Name + status pill ───────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            user.name,
                            style: tt.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusColor.withOpacity(0.4),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            _statusLabel(user.status, l10n),
                            style: tt.labelSmall?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),
                    Text(
                      l10n.user_details,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 16),
                    Divider(color: cs.outlineVariant.withOpacity(0.4)),
                    const SizedBox(height: 16),

                    // ── Detail grid ──────────────────────────────
                    _DetailGrid(items: details),

                    const SizedBox(height: 20),

                    // ── Actions ──────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: permissionAction(
                              context,
                              'user.edit',
                              onEdit,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: Text(l10n.cat_edit),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: permissionAction(
                              context,
                              'user.deactivate',
                              onDelete,
                            ),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Color(0xFFEF4444),
                            ),
                            label: Text(
                              l10n.cat_delete,
                              style: const TextStyle(color: Color(0xFFEF4444)),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              side: const BorderSide(
                                color: Color(0xFFEF4444),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).viewInsets.bottom + 28,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail grid helpers
// ─────────────────────────────────────────────────────────────────────────────

class _DetailGrid extends StatelessWidget {
  final List<_DetailItem> items;
  const _DetailGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    final rows = <List<_DetailItem>>[];
    for (var i = 0; i < items.length; i += 2) {
      rows.add(items.sublist(i, (i + 2).clamp(0, items.length)));
    }
    return Column(
      children: rows
          .map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(child: _DetailTile(item: row[0])),
                  if (row.length > 1) ...[
                    const SizedBox(width: 12),
                    Expanded(child: _DetailTile(item: row[1])),
                  ] else
                    const Expanded(child: SizedBox()),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _DetailItem {
  final IconData icon;
  final String label;
  final String value;
  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _DetailTile extends StatelessWidget {
  final _DetailItem item;
  const _DetailTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? cs.surfaceContainerHighest.withOpacity(0.6)
            : cs.primary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? cs.outlineVariant.withOpacity(0.3)
              : cs.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(item.icon, size: 14, color: cs.primary.withOpacity(0.8)),
              const SizedBox(width: 5),
              Text(
                item.label,
                style: tt.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.value,
            style: tt.bodyMedium?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pagination bar (mobile only — desktop's right column list has no pager)
// ─────────────────────────────────────────────────────────────────────────────

class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int pageCount;
  final void Function(int) onPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.pageCount,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outlineVariant.withOpacity(0.4)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: currentPage > 0
                ? () => onPageChanged(currentPage - 1)
                : null,
            color: cs.primary,
          ),
          ...List.generate(pageCount, (i) {
            final show =
                pageCount <= 5 ||
                i == 0 ||
                i == pageCount - 1 ||
                (i - currentPage).abs() <= 1;
            if (!show) {
              if (i == 1 && currentPage > 2) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    '…',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                );
              }
              if (i == pageCount - 2 && currentPage < pageCount - 3) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    '…',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                );
              }
              return const SizedBox.shrink();
            }
            final isActive = i == currentPage;
            return GestureDetector(
              onTap: () => onPageChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive ? cs.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: isActive
                      ? null
                      : Border.all(color: cs.outlineVariant),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${i + 1}',
                  style: tt.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isActive ? cs.onPrimary : cs.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: currentPage < pageCount - 1
                ? () => onPageChanged(currentPage + 1)
                : null,
            color: cs.primary,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.people_outline,
            size: 56,
            color: cs.onSurfaceVariant.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.user_noUsers,
            style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
