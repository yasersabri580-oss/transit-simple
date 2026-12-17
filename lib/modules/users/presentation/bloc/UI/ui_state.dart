import 'package:equatable/equatable.dart';
import 'package:transit/core/shell/desktop_shell.dart';

class UserUIState extends Equatable {
  static const _unset = Object();

  // Panels
  final bool isLeftPanelVisible;
  final bool isRightPanelVisible;
  final bool isBottomPanelVisible;

  // Forms
  final bool isAddFormVisible;
  final bool isEditFormVisible;

  // Shell
  final ShellController? shell;
  final bool isAppDrawerOpen;

  // Selection
  final String? selectedUserUuid;
  final String? selectedRoleUuid;

  // Filters
  final String selectedStatusFilter;
  final String? selectedRoleUuidFilter;

  // Activity tab
  final int activeActivityTab;

  final String searchText;

  final bool isEditingUser;

  const UserUIState({
    this.isLeftPanelVisible = true,
    this.isRightPanelVisible = true,
    this.isBottomPanelVisible = false,
    this.isAddFormVisible = false,
    this.isEditFormVisible = false,
    this.shell,
    this.isAppDrawerOpen = false,
    this.searchText = '',
    this.selectedUserUuid,
    this.selectedRoleUuid,
    this.selectedStatusFilter = 'active',
    this.selectedRoleUuidFilter,
    this.activeActivityTab = 0,
    this.isEditingUser = false,
  });

  UserUIState copyWith({
    bool? isLeftPanelVisible,
    bool? isRightPanelVisible,
    bool? isBottomPanelVisible,
    bool? isAddFormVisible,
    bool? isEditFormVisible,

    Object? shell = _unset,

    bool? isAppDrawerOpen,

    Object? selectedUserUuid = _unset,
    Object? selectedRoleUuid = _unset,

    String? selectedStatusFilter,

    Object? selectedRoleUuidFilter = _unset,

    int? activeActivityTab,

    String? searchText,

    bool? isEditingUser,
  }) {
    return UserUIState(
      isLeftPanelVisible: isLeftPanelVisible ?? this.isLeftPanelVisible,

      isRightPanelVisible: isRightPanelVisible ?? this.isRightPanelVisible,

      isBottomPanelVisible: isBottomPanelVisible ?? this.isBottomPanelVisible,

      isAddFormVisible: isAddFormVisible ?? this.isAddFormVisible,

      isEditFormVisible: isEditFormVisible ?? this.isEditFormVisible,

      shell: identical(shell, _unset) ? this.shell : shell as ShellController?,

      isAppDrawerOpen: isAppDrawerOpen ?? this.isAppDrawerOpen,

      selectedUserUuid: identical(selectedUserUuid, _unset)
          ? this.selectedUserUuid
          : selectedUserUuid as String?,

      selectedRoleUuid: identical(selectedRoleUuid, _unset)
          ? this.selectedRoleUuid
          : selectedRoleUuid as String?,

      selectedStatusFilter: selectedStatusFilter ?? this.selectedStatusFilter,

      selectedRoleUuidFilter: identical(selectedRoleUuidFilter, _unset)
          ? this.selectedRoleUuidFilter
          : selectedRoleUuidFilter as String?,

      activeActivityTab: activeActivityTab ?? this.activeActivityTab,

      searchText: searchText ?? this.searchText,

      isEditingUser: isEditingUser ?? this.isEditingUser,
    );
  }

  @override
  List<Object?> get props => [
    isLeftPanelVisible,
    isRightPanelVisible,
    isBottomPanelVisible,
    isAddFormVisible,
    isEditFormVisible,
    shell,
    isAppDrawerOpen,
    selectedUserUuid,
    selectedRoleUuid,
    selectedStatusFilter,
    selectedRoleUuidFilter,
    activeActivityTab,
    searchText,
    isEditingUser,
  ];
}
