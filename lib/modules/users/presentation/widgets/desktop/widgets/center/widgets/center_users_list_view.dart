import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/data/model/user_model.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/user_state.dart';
import 'package:transit/modules/users/presentation/widgets/selected_user_header.dart';

class DesktopCenterUsersListViewPanel extends StatelessWidget {
  const DesktopCenterUsersListViewPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = RolesL10n(l10n.localeName);
    final colorScheme = Theme.of(context).colorScheme;

    return BlocSelector<UserBloc, UserState, List<UserModel>>(
      selector: (state) {
        return state.users;
      },
      builder: (context, users) {
        return BlocSelector<UserUIBloc, UserUIState, (String, String?, String)>(
          selector: (state) {
            return (
              state.searchText,
              state.selectedRoleUuidFilter,
              state.selectedStatusFilter,
            );
          },
          builder: (context, filters) {
            final (searchText, selectedRoleUuidFilter, selectedStatusFilter) =
                filters;

            final query = searchText.trim().toLowerCase();

            final filteredUsers = users.where((user) {
              final matchesSearch =
                  query.isEmpty ||
                  user.name.toLowerCase().contains(query) ||
                  user.email.toLowerCase().contains(query);

              /* final matchesRole =
              selectedRoleUuidFilter == null ||
              user.roleUuid == selectedRoleUuidFilter;
 */
              final matchesStatus =
                  selectedStatusFilter == 'all' ||
                  user.status == selectedStatusFilter;

              return matchesSearch && matchesStatus;
            }).toList();

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels.usersOverview,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    labels.usersTotal(filteredUsers.length),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colorScheme.onSurface.withOpacity(0.45),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DesktopStatTile(
                          icon: Icons.people_outline_rounded,
                          color: AppSemanticColors.blue,
                          label: labels.totalUsers,
                          value: '${filteredUsers.length}',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: DesktopStatTile(
                          icon: Icons.check_circle_outline_rounded,
                          color: AppSemanticColors.green,
                          label: l10n.common_active,
                          value:
                              '${filteredUsers.where((u) => u.status.toLowerCase() == 'active').length}',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: DesktopStatTile(
                          icon: Icons.toggle_off_outlined,
                          color: AppSemanticColors.purple,
                          label: l10n.common_inactive,
                          value:
                              '${filteredUsers.where((u) => u.status.toLowerCase() == 'inactive').length}',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: DesktopStatTile(
                          icon: Icons.block_outlined,
                          color: AppSemanticColors.red,
                          label: labels.banned,
                          value:
                              '${filteredUsers.where((u) => u.status.toLowerCase() == 'banned').length}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: filteredUsers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline_rounded,
                                  size: 56,
                                  color: colorScheme.onSurfaceVariant
                                      .withOpacity(0.4),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.user_noUsers,
                                  style: TextStyle(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(0, 8, 0, 20),
                            itemCount: filteredUsers.length,

                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 4),
                            itemBuilder: (context, index) {
                              final user = users[index];

                              final statusColor = _statusColor(user.status);

                              return BlocSelector<
                                UserUIBloc,
                                UserUIState,
                                bool
                              >(
                                selector: (state) {
                                  return state.selectedUserUuid ==
                                      user.syncUuid;
                                },

                                builder: (context, isSelected) {
                                  return InkWell(
                                    onDoubleTap: () {
                                      UserRoleTag? roleTag = context
                                          .read<AccessibilityBloc>()
                                          .state
                                          .getUserRoleTag(user.syncUuid);

                                      context.read<UserUIBloc>().add(
                                        EditUserEvent(
                                          user.syncUuid,
                                          roleTag?.userRole.roleSyncUuid,
                                        ),
                                      );
                                    },
                                    onTap: () {
                                      context.read<UserUIBloc>().add(
                                        SelectUserEvent(user.syncUuid),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 13,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? colorScheme.primary.withOpacity(
                                                0.08,
                                              )
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected
                                              ? colorScheme.primary.withOpacity(
                                                  0.2,
                                                )
                                              : colorScheme.outline.withOpacity(
                                                  0.1,
                                                ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            child: Text(
                                              user.name.isNotEmpty
                                                  ? user.name
                                                        .substring(0, 1)
                                                        .toUpperCase()
                                                  : 'U',
                                              style: const TextStyle(
                                                color: Color(0xFF174C7A),
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  user.name,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        colorScheme.onSurface,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  user.email.isNotEmpty
                                                      ? user.email
                                                      : user.username,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: colorScheme.onSurface
                                                        .withOpacity(0.6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColor.withOpacity(
                                                0.12,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              userStatusLabel(user.status, l10n),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: statusColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppSemanticColors.green;
      case 'inactive':
        return AppSemanticColors.purple;
      case 'banned':
      case 'suspended':
        return AppSemanticColors.red;
      default:
        return AppSemanticColors.blue;
    }
  }
}
