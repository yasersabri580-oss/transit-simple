import 'package:transit/modules/users/presentation/widgets/user_role_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/extension/app_context_extension.dart';
import 'package:transit/modules/users/accessibility/domain/entities/role_entity.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_state.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/core/widgets/compound/app_input_fields.dart';

// users filter body — general filters for the users list, not tied to a
// single selected user.
class UserFilterBody extends StatelessWidget {
  const UserFilterBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.common_filter, style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          AppSearchField(
            hint: context.l10n.common_search,
            debounce: Duration.zero,
            onChanged: (value) {
              context.read<UserUIBloc>().add(SearchUsersEvent(value));
            },
          ),

          const SizedBox(height: 12),
          BlocSelector<
            AccessibilityBloc,
            AccessibilityState,
            (bool isLoading, List<RoleEntity> roles)
          >(
            selector: (state) => (state.isLoading, state.roles),
            builder: (context, data) {
              final (isLoading, roles) = data;

              return StatefulBuilder(
                builder:
                    (
                      BuildContext context,
                      void Function(void Function()) setState,
                    ) {
                      return DropdownButtonFormField<String>(
                        initialValue: context
                            .read<UserUIBloc>()
                            .state
                            .selectedRoleUuid,
                        isDense: true,
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: context.l10n.user_role,
                          border: const OutlineInputBorder(),
                          suffixIcon: isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        items: roles
                            .map(
                              (role) => DropdownMenuItem<String>(
                                value: role.syncUuid,
                                child: Text(
                                  userDisplayRole(
                                    role.name,
                                    role.displayName,
                                    context.l10n.localeName,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: isLoading
                            ? null
                            : (value) => setState(() {
                                context.read<UserUIBloc>().add(
                                  SelectRoleEvent(value ?? ""),
                                );
                              }),
                      );
                    },
              );
            },
          ),
          const SizedBox(height: 12),
          StatefulBuilder(
            builder: (context, setState) {
              return DropdownButtonFormField<String>(
                initialValue: context
                    .read<UserUIBloc>()
                    .state
                    .selectedStatusFilter,
                isDense: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: context.l10n.user_status,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: "active",
                    child: Text(context.l10n.common_active),
                  ),
                  DropdownMenuItem(
                    value: "inactive",
                    child: Text(context.l10n.common_inactive),
                  ),
                  DropdownMenuItem(
                    value: "suspended",
                    child: Text(context.l10n.user_suspended),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    context.read<UserUIBloc>().add(
                      ChangeUsersFilterStatusEvent(value ?? 'active'),
                    );
                  });
                },
              );
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
