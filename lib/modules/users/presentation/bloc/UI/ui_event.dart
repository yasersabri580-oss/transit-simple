import 'package:transit/core/shell/desktop_shell.dart';

abstract class UserUIEvent {
  const UserUIEvent();
}

// -----------------------------------------------------------------------------
// Panels
// -----------------------------------------------------------------------------

class ToggleLeftPanelEvent extends UserUIEvent {
  const ToggleLeftPanelEvent();
}

class ToggleRightPanelEvent extends UserUIEvent {
  const ToggleRightPanelEvent();
}

class ToggleBottomPanelEvent extends UserUIEvent {
  const ToggleBottomPanelEvent();
}

class ToggleAppDrawerEvent extends UserUIEvent {
  const ToggleAppDrawerEvent();
}

// -----------------------------------------------------------------------------
// Forms
// -----------------------------------------------------------------------------

class ToggleAddFormEvent extends UserUIEvent {
  const ToggleAddFormEvent();
}

class ToggleEditFormEvent extends UserUIEvent {
  const ToggleEditFormEvent();
}

// -----------------------------------------------------------------------------
// User Selection
// -----------------------------------------------------------------------------

class SelectUserEvent extends UserUIEvent {
  final String? userUuid;

  const SelectUserEvent(this.userUuid);
}

class EditUserEvent extends UserUIEvent {
  final String? userUuid;
  final String? roleUuid;
  EditUserEvent(this.userUuid, this.roleUuid);
}

// -----------------------------------------------------------------------------
// Search / Filters
// -----------------------------------------------------------------------------

class SearchUsersEvent extends UserUIEvent {
  final String searchText;

  const SearchUsersEvent(this.searchText);
}

class ChangeUsersFilterStatusEvent extends UserUIEvent {
  final String status;

  const ChangeUsersFilterStatusEvent(this.status);
}

class SelectUserRoleFilterEvent extends UserUIEvent {
  final String? roleUuid;

  const SelectUserRoleFilterEvent(this.roleUuid);
}

// -----------------------------------------------------------------------------
// Activity
// -----------------------------------------------------------------------------

class SetActiveActivityTabEvent extends UserUIEvent {
  final int tab;

  const SetActiveActivityTabEvent(this.tab);
}

// -----------------------------------------------------------------------------
// Role Selection
// -----------------------------------------------------------------------------

class SelectRoleEvent extends UserUIEvent {
  final String? roleUuid;

  const SelectRoleEvent(this.roleUuid);
}

class SetShellEvent extends UserUIEvent {
  final ShellController? shell;

  const SetShellEvent(this.shell);
}
