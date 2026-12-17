import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/modules/auth/data/auth_sessions_repository.dart';

class AuthSessionsState {
  const AuthSessionsState({
    this.loading = false,
    this.adminLoading = false,
    this.busy = false,
    this.own = const [],
    this.tenant = const [],
    this.nextOwnOffset,
    this.nextAdminOffset,
    this.error = false,
    this.adminError = false,
    this.actionError = false,
  });

  final bool loading;
  final bool adminLoading;
  final bool busy;
  final List<AuthSessionRecord> own;
  final List<AuthSessionRecord> tenant;
  final int? nextOwnOffset;
  final int? nextAdminOffset;
  final bool error;
  final bool adminError;
  final bool actionError;

  AuthSessionsState copyWith({
    bool? loading,
    bool? adminLoading,
    bool? busy,
    List<AuthSessionRecord>? own,
    List<AuthSessionRecord>? tenant,
    int? nextOwnOffset,
    bool clearNextOwnOffset = false,
    int? nextAdminOffset,
    bool clearNextAdminOffset = false,
    bool? error,
    bool? adminError,
    bool? actionError,
  }) => AuthSessionsState(
    loading: loading ?? this.loading,
    adminLoading: adminLoading ?? this.adminLoading,
    busy: busy ?? this.busy,
    own: own ?? this.own,
    tenant: tenant ?? this.tenant,
    nextOwnOffset: clearNextOwnOffset
        ? null
        : nextOwnOffset ?? this.nextOwnOffset,
    nextAdminOffset: clearNextAdminOffset
        ? null
        : nextAdminOffset ?? this.nextAdminOffset,
    error: error ?? this.error,
    adminError: adminError ?? this.adminError,
    actionError: actionError ?? this.actionError,
  );
}

class AuthSessionsCubit extends Cubit<AuthSessionsState> {
  AuthSessionsCubit(this._repository) : super(const AuthSessionsState());
  final AuthSessionsRepository _repository;

  void _safeEmit(AuthSessionsState value) {
    if (!isClosed) emit(value);
  }

  Future<void> load({required bool includeTenant}) async {
    if (isClosed) return;
    _safeEmit(state.copyWith(loading: true, error: false, actionError: false));
    try {
      final page = await _repository.own();
      _safeEmit(
        state.copyWith(
          loading: false,
          own: page.sessions,
          nextOwnOffset: page.nextOffset,
          clearNextOwnOffset: page.nextOffset == null,
        ),
      );
    } catch (_) {
      _safeEmit(state.copyWith(loading: false, error: true));
    }
    if (includeTenant && !isClosed) await loadTenant();
  }

  Future<void> moreOwn() async {
    if (isClosed) return;
    final offset = state.nextOwnOffset;
    if (offset == null || state.loading) return;
    _safeEmit(state.copyWith(loading: true, error: false));
    try {
      final page = await _repository.own(offset: offset);
      _safeEmit(
        state.copyWith(
          loading: false,
          own: [...state.own, ...page.sessions],
          nextOwnOffset: page.nextOffset,
          clearNextOwnOffset: page.nextOffset == null,
        ),
      );
    } catch (_) {
      _safeEmit(state.copyWith(loading: false, error: true));
    }
  }

  Future<void> loadTenant() async {
    if (isClosed) return;
    _safeEmit(state.copyWith(adminLoading: true, adminError: false));
    try {
      final page = await _repository.tenant();
      _safeEmit(
        state.copyWith(
          adminLoading: false,
          tenant: page.sessions,
          nextAdminOffset: page.nextOffset,
          clearNextAdminOffset: page.nextOffset == null,
        ),
      );
    } catch (_) {
      _safeEmit(state.copyWith(adminLoading: false, adminError: true));
    }
  }

  Future<void> moreTenant() async {
    if (isClosed) return;
    final offset = state.nextAdminOffset;
    if (offset == null || state.adminLoading) return;
    _safeEmit(state.copyWith(adminLoading: true, adminError: false));
    try {
      final page = await _repository.tenant(offset: offset);
      _safeEmit(
        state.copyWith(
          adminLoading: false,
          tenant: [...state.tenant, ...page.sessions],
          nextAdminOffset: page.nextOffset,
          clearNextAdminOffset: page.nextOffset == null,
        ),
      );
    } catch (_) {
      _safeEmit(state.copyWith(adminLoading: false, adminError: true));
    }
  }

  Future<void> revokeOwn(String uuid, {required bool includeTenant}) =>
      _revoke(() => _repository.revokeOwn(uuid), includeTenant: includeTenant);

  Future<void> revokeOthers({required bool includeTenant}) =>
      _revoke(_repository.revokeOthers, includeTenant: includeTenant);

  Future<void> revokeTenant(String uuid) =>
      _revoke(() => _repository.revokeTenantSession(uuid), includeTenant: true);

  Future<bool> revokeTenantUser(String userUuid, {bool reload = true}) async {
    if (isClosed || state.busy) return false;
    _safeEmit(state.copyWith(busy: true, actionError: false));
    try {
      await _repository.revokeTenantUser(userUuid);
      _safeEmit(state.copyWith(busy: false));
      if (reload) await load(includeTenant: true);
      return true;
    } catch (_) {
      _safeEmit(state.copyWith(busy: false, actionError: true));
      return false;
    }
  }

  Future<bool> revokeCompany(String password) async {
    if (isClosed || state.busy) return false;
    _safeEmit(state.copyWith(busy: true, actionError: false));
    try {
      await _repository.revokeCompany(password);
      _safeEmit(state.copyWith(busy: false));
      return true;
    } catch (_) {
      _safeEmit(state.copyWith(busy: false, actionError: true));
      return false;
    }
  }

  Future<void> _revoke(
    Future<void> Function() action, {
    required bool includeTenant,
  }) async {
    if (isClosed || state.busy) return;
    _safeEmit(state.copyWith(busy: true, actionError: false));
    try {
      await action();
      _safeEmit(state.copyWith(busy: false));
      await load(includeTenant: includeTenant);
    } catch (_) {
      _safeEmit(state.copyWith(busy: false, actionError: true));
    }
  }
}
