import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/users/data/user_invitations_repository.dart';

class UserInvitationsState {
  const UserInvitationsState({
    this.loading = false,
    this.busy = false,
    this.error = false,
    this.actionError = false,
    this.items = const [],
    this.roles = const [],
    this.parties = const [],
    this.nextOffset,
  });
  final bool loading;
  final bool busy;
  final bool error;
  final bool actionError;
  final List<UserInvitation> items;
  final List<UserInviteRole> roles;
  final List<UserInviteParty> parties;
  final int? nextOffset;

  UserInvitationsState copyWith({
    bool? loading,
    bool? busy,
    bool? error,
    bool? actionError,
    List<UserInvitation>? items,
    List<UserInviteRole>? roles,
    List<UserInviteParty>? parties,
    int? nextOffset,
    bool clearNextOffset = false,
  }) => UserInvitationsState(
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    error: error ?? this.error,
    actionError: actionError ?? this.actionError,
    items: items ?? this.items,
    roles: roles ?? this.roles,
    parties: parties ?? this.parties,
    nextOffset: clearNextOffset ? null : nextOffset ?? this.nextOffset,
  );
}

class UserInvitationsCubit extends Cubit<UserInvitationsState> {
  UserInvitationsCubit(this._repository) : super(const UserInvitationsState());
  final UserInvitationsRepository _repository;

  void _safe(UserInvitationsState next) {
    if (!isClosed) emit(next);
  }

  Future<void> load({bool includeParties = false}) async {
    if (isClosed) return;
    _safe(state.copyWith(loading: true, error: false));
    try {
      final page = await _repository.list();
      List<UserInviteRole> roles;
      try {
        roles = await _repository.roles();
      } catch (_) {
        roles = const [];
      }
      List<UserInviteParty> parties = state.parties;
      if (includeParties) {
        try {
          parties = await _repository.parties();
        } catch (_) {
          parties = const [];
        }
      }
      _safe(
        state.copyWith(
          loading: false,
          items: page.items,
          roles: roles,
          parties: parties,
          nextOffset: page.nextOffset,
          clearNextOffset: page.nextOffset == null,
        ),
      );
    } catch (_) {
      _safe(state.copyWith(loading: false, error: true));
    }
  }

  Future<void> more() async {
    if (isClosed || state.loading || state.nextOffset == null) return;
    final offset = state.nextOffset!;
    _safe(state.copyWith(loading: true, error: false));
    try {
      final page = await _repository.list(offset: offset);
      _safe(
        state.copyWith(
          loading: false,
          items: [...state.items, ...page.items],
          nextOffset: page.nextOffset,
          clearNextOffset: page.nextOffset == null,
        ),
      );
    } catch (_) {
      _safe(state.copyWith(loading: false, error: true));
    }
  }

  Future<String?> create({
    required String name,
    required String email,
    required String roleUuid,
    String? partyUuid,
    String? branchUuid,
  }) async {
    if (isClosed || state.busy) return null;
    _safe(state.copyWith(busy: true, actionError: false));
    try {
      final delivery = await _repository.create(
        name: name,
        email: email,
        roleUuid: roleUuid,
        partyUuid: partyUuid,
        branchUuid: branchUuid,
      );
      _safe(state.copyWith(busy: false));
      await load();
      return delivery;
    } catch (_) {
      _safe(state.copyWith(busy: false, actionError: true));
      return null;
    }
  }

  Future<void> resend(String uuid) => _act(() => _repository.resend(uuid));
  Future<void> cancel(String uuid) => _act(() async {
    await _repository.cancel(uuid);
    return 'canceled';
  });

  Future<void> _act(Future<String> Function() action) async {
    if (isClosed || state.busy) return;
    _safe(state.copyWith(busy: true, actionError: false));
    try {
      await action();
      _safe(state.copyWith(busy: false));
      await load();
    } catch (_) {
      _safe(state.copyWith(busy: false, actionError: true));
    }
  }
}
