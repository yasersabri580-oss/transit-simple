import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/dashboard/presentation/pages/dashboard.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_state.dart';

class UserUIBloc extends Bloc<UserUIEvent, UserUIState> {
  UserUIBloc() : super(const UserUIState()) {
    on<ToggleLeftPanelEvent>(_onToggleLeftPanel);
    on<ToggleRightPanelEvent>(_onToggleRightPanel);
    on<ToggleBottomPanelEvent>(_onToggleBottomPanel);

    on<ToggleAddFormEvent>(_onToggleAddForm);
    on<ToggleEditFormEvent>(_onToggleEditForm);

    on<SelectUserEvent>(_onSelectUser);
    on<SelectRoleEvent>(_onSelectRole);

    on<SearchUsersEvent>(_onSearchUsers);
    on<ChangeUsersFilterStatusEvent>(_onChangeStatusFilter);
    on<SelectUserRoleFilterEvent>(_onSelectRoleFilter);

    on<SetActiveActivityTabEvent>(_onSetActiveActivityTab);

    on<ToggleAppDrawerEvent>(_onToggleAppDrawer);

    on<EditUserEvent>(_onEditUser);

    on<SetShellEvent>((event, emit) {
      emit(state.copyWith(shell: event.shell));
    });
  }

  void _onToggleLeftPanel(
    ToggleLeftPanelEvent event,
    Emitter<UserUIState> emit,
  ) {
    emit(state.copyWith(isLeftPanelVisible: !state.isLeftPanelVisible));
  }

  // select user and toggle isEditingUser
  void _onEditUser(EditUserEvent event, Emitter<UserUIState> emit) {
    emit(
      state.copyWith(
        selectedUserUuid: event.userUuid,
        selectedRoleUuid: event.roleUuid,
        isEditingUser:
            event.userUuid != null &&
            (!state.isEditingUser || state.selectedUserUuid != event.userUuid),
        activeActivityTab: 1,
      ),
    );
  }

  void _onToggleRightPanel(
    ToggleRightPanelEvent event,
    Emitter<UserUIState> emit,
  ) {
    emit(state.copyWith(isRightPanelVisible: !state.isRightPanelVisible));
  }

  void _onToggleBottomPanel(
    ToggleBottomPanelEvent event,
    Emitter<UserUIState> emit,
  ) {
    emit(state.copyWith(isBottomPanelVisible: !state.isBottomPanelVisible));
  }

  void _onToggleAddForm(ToggleAddFormEvent event, Emitter<UserUIState> emit) {
    emit(state.copyWith(isAddFormVisible: !state.isAddFormVisible));
  }

  void _onToggleEditForm(ToggleEditFormEvent event, Emitter<UserUIState> emit) {
    emit(state.copyWith(isEditFormVisible: !state.isEditFormVisible));
  }

  void _onSelectUser(SelectUserEvent event, Emitter<UserUIState> emit) {
    emit(
      state.copyWith(selectedUserUuid: event.userUuid, isEditingUser: false),
    );
  }

  void _onSelectRole(SelectRoleEvent event, Emitter<UserUIState> emit) {
    emit(
      state.copyWith(selectedRoleUuid: event.roleUuid, isEditingUser: false),
    );
  }

  void _onSearchUsers(SearchUsersEvent event, Emitter<UserUIState> emit) {
    emit(state.copyWith(searchText: event.searchText));
  }

  void _onChangeStatusFilter(
    ChangeUsersFilterStatusEvent event,
    Emitter<UserUIState> emit,
  ) {
    emit(state.copyWith(selectedStatusFilter: event.status));
  }

  void _onSelectRoleFilter(
    SelectUserRoleFilterEvent event,
    Emitter<UserUIState> emit,
  ) {
    emit(state.copyWith(selectedRoleUuidFilter: event.roleUuid));
  }

  void _onSetActiveActivityTab(
    SetActiveActivityTabEvent event,
    Emitter<UserUIState> emit,
  ) {
    emit(state.copyWith(activeActivityTab: event.tab));
  }

  void _onToggleAppDrawer(
    ToggleAppDrawerEvent event,
    Emitter<UserUIState> emit,
  ) {
    /*  drawerController.toggleVisibility();

    final isVisible = !drawerController.isCompletelyHidden;

    if (isVisible) {
      drawerController.open();
    } else {
      drawerController.close();
    }
 */
    emit(state.copyWith(isAppDrawerOpen: false));
  }
}
