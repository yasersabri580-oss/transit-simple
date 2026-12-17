import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/permissions/permission_dependencies.dart';
import 'package:transit/modules/users/presentation/widgets/permission_models.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';

enum PermissionFilter { all, granted, notGranted }

class RolePermissionsEditorState extends Equatable {
  static const _unset = Object();

  /// RoleEntity.syncUuid
  final String? roleUuid;
  final int? authorizationRevision;
  final int? latestRevision;

  /// Saved permission server IDs.
  ///
  /// Permission.syncUuid = Server Permission ID
  final Set<String> baselinePermissionIds;

  /// Current unsaved selection.
  final Set<String> draftPermissionIds;

  final String query;
  final PermissionFilter filter;

  final bool isSaving;

  const RolePermissionsEditorState({
    this.roleUuid,
    this.authorizationRevision,
    this.latestRevision,
    this.baselinePermissionIds = const {},
    this.draftPermissionIds = const {},
    this.query = '',
    this.filter = PermissionFilter.all,
    this.isSaving = false,
  });

  // ---------------------------------------------------------------------------
  // Derived state
  // ---------------------------------------------------------------------------

  bool get isDirty => !_setsEqual(baselinePermissionIds, draftPermissionIds);

  bool get hasActiveFilter =>
      query.isNotEmpty || filter != PermissionFilter.all;

  int get addedCount =>
      draftPermissionIds.difference(baselinePermissionIds).length;

  int get removedCount =>
      baselinePermissionIds.difference(draftPermissionIds).length;

  /// Permission Server IDs to grant.
  Set<int> get idsToGrant => draftPermissionIds
      .difference(baselinePermissionIds)
      .map(int.tryParse)
      .whereType<int>()
      .toSet();

  /// Permission Server IDs to revoke.
  Set<int> get idsToRevoke => baselinePermissionIds
      .difference(draftPermissionIds)
      .map(int.tryParse)
      .whereType<int>()
      .toSet();

  bool isGranted(String permissionServerId) {
    return draftPermissionIds.contains(permissionServerId);
  }

  bool isChanged(String permissionServerId) {
    return draftPermissionIds.contains(permissionServerId) !=
        baselinePermissionIds.contains(permissionServerId);
  }

  RolePermissionsEditorState copyWith({
    Object? roleUuid = _unset,
    int? authorizationRevision,
    int? latestRevision,
    Set<String>? baselinePermissionIds,
    Set<String>? draftPermissionIds,
    String? query,
    PermissionFilter? filter,
    bool? isSaving,
  }) {
    return RolePermissionsEditorState(
      roleUuid: identical(roleUuid, _unset)
          ? this.roleUuid
          : roleUuid as String?,
      authorizationRevision:
          authorizationRevision ?? this.authorizationRevision,
      latestRevision: latestRevision ?? this.latestRevision,
      baselinePermissionIds:
          baselinePermissionIds ?? this.baselinePermissionIds,
      draftPermissionIds: draftPermissionIds ?? this.draftPermissionIds,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    roleUuid,
    authorizationRevision,
    latestRevision,
    baselinePermissionIds,
    draftPermissionIds,
    query,
    filter,
    isSaving,
  ];

  static bool _setsEqual<T>(Set<T> a, Set<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;

    return a.containsAll(b);
  }
}

String normalizeSearch(String input) {
  return input
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ى', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('\u200c', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class RolePermissionsEditorCubit extends Cubit<RolePermissionsEditorState> {
  RolePermissionsEditorCubit({String? roleUuid, int? authorizationRevision})
    : super(
        RolePermissionsEditorState(
          roleUuid: roleUuid,
          authorizationRevision: authorizationRevision,
        ),
      );
  Set<String>? _latestPermissions;
  int? _latestRevision;
  Set<String>? _savingDraft;
  Map<String, String> _namesById = const {};
  Map<String, String> _idsByName = const {};

  void configureCatalog(Iterable<PermissionItem> items) {
    _namesById = {for (final item in items) item.id: item.name};
    _idsByName = {for (final item in items) item.name: item.id};
  }

  Set<String> _effectiveIds(Set<String> explicitIds) {
    final names = effectivePermissions([
      for (final id in explicitIds)
        if (_namesById.containsKey(id)) _namesById[id]!,
    ]);
    return {
      ...explicitIds,
      for (final name in names)
        if (_idsByName.containsKey(name)) _idsByName[name]!,
    };
  }

  bool isGranted(String id) =>
      _effectiveIds(state.draftPermissionIds).contains(id);

  bool isRequired(String id) =>
      _effectiveIds(state.draftPermissionIds.difference({id})).contains(id);

  // ---------------------------------------------------------------------------
  // Query / Filter
  // ---------------------------------------------------------------------------

  void setQuery(String raw) {
    final normalized = normalizeSearch(raw);

    if (normalized == state.query) {
      return;
    }

    emit(state.copyWith(query: normalized));
  }

  void setFilter(PermissionFilter filter) {
    if (filter == state.filter) {
      return;
    }

    emit(state.copyWith(filter: filter));
  }

  // ---------------------------------------------------------------------------
  // Permission Editing
  // ---------------------------------------------------------------------------

  void toggle(String permissionServerId, bool granted) {
    setMany([permissionServerId], granted);
  }

  void setMany(Iterable<String> permissionServerIds, bool granted) {
    if (state.isSaving) {
      return;
    }

    final next = {...state.draftPermissionIds};

    if (granted) {
      next.addAll(permissionServerIds);
    } else {
      next.removeAll(permissionServerIds);
      // A direct checkbox cannot revoke a prerequisite while an action still
      // needs it. Bulk clear may remove both action and prerequisite together.
      for (final id in permissionServerIds) {
        if (_effectiveIds(next).contains(id) &&
            state.draftPermissionIds.contains(id)) {
          next.add(id);
        }
      }
    }

    if (_setsEqual(next, state.draftPermissionIds)) {
      return;
    }

    emit(state.copyWith(draftPermissionIds: next));
  }

  // ---------------------------------------------------------------------------
  // Draft
  // ---------------------------------------------------------------------------

  void discard() {
    if (state.isSaving || !state.isDirty) {
      return;
    }

    emit(
      state.copyWith(
        baselinePermissionIds: _latestPermissions,
        draftPermissionIds: {
          ...(_latestPermissions ?? state.baselinePermissionIds),
        },
        authorizationRevision: _latestRevision,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sync from AccessibilityBloc / local DB
  // ---------------------------------------------------------------------------

  void syncSavedPermissions(
    Set<String> permissionServerIds, {
    int? authorizationRevision,
  }) {
    final revision = authorizationRevision ?? state.authorizationRevision;
    if (revision != null &&
        revision < (_latestRevision ?? state.authorizationRevision ?? 0)) {
      return;
    }
    _latestPermissions = {...permissionServerIds};
    _latestRevision = revision;
    // A notification cannot acknowledge an in-flight command. Keep its diff
    // frozen until its own response arrives; remember the newer snapshot.
    if (state.isSaving) {
      emit(state.copyWith(latestRevision: revision));
      return;
    }
    final sameBaseline = _setsEqual(
      state.baselinePermissionIds,
      permissionServerIds,
    );

    if (sameBaseline && (_latestRevision == state.authorizationRevision)) {
      return;
    }

    final added = state.draftPermissionIds.difference(
      state.baselinePermissionIds,
    );
    final removed = state.baselinePermissionIds.difference(
      state.draftPermissionIds,
    );

    emit(
      state.copyWith(
        baselinePermissionIds: {...permissionServerIds},
        authorizationRevision: _latestRevision,
        latestRevision: _latestRevision,
        // Boolean grant/revoke sets have an unambiguous three-way merge:
        // independent server edits survive, and identical concurrent edits
        // converge. The backend still enforces protected permissions.
        draftPermissionIds: {...permissionServerIds, ...added}
          ..removeAll(removed),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Save lifecycle
  // ---------------------------------------------------------------------------

  void savingStarted() {
    if (state.isSaving || !state.isDirty) {
      return;
    }

    _savingDraft = {...state.draftPermissionIds};
    emit(state.copyWith(isSaving: true));
  }

  /// فقط زمانی AccessibilityBloc واقعاً save را موفق اعلام کرد.
  void savingSucceeded({int? authorizationRevision}) {
    final committed = _savingDraft ?? state.draftPermissionIds;
    final revision = authorizationRevision ?? state.authorizationRevision;
    final useLatest =
        _latestPermissions != null &&
        _latestRevision != null &&
        revision != null &&
        _latestRevision! >= revision;
    final baseline = useLatest ? _latestPermissions! : committed;
    _latestPermissions = {...baseline};
    _latestRevision = useLatest ? _latestRevision : revision;
    _savingDraft = null;
    emit(
      state.copyWith(
        baselinePermissionIds: {...baseline},
        draftPermissionIds: {...baseline},
        authorizationRevision: _latestRevision,
        latestRevision: _latestRevision,
        isSaving: false,
      ),
    );
  }

  /// در failure، draft حفظ می‌شود.
  void savingFailed() {
    if (!state.isSaving) {
      return;
    }

    _savingDraft = null;
    emit(state.copyWith(isSaving: false));
    if (_latestPermissions != null) {
      syncSavedPermissions(
        _latestPermissions!,
        authorizationRevision: _latestRevision,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Read helpers
  // ---------------------------------------------------------------------------

  int grantedCount(Iterable<PermissionItem> items) {
    return items.where((permission) => isGranted(permission.id)).length;
  }

  List<PermissionItem> visibleItems(
    List<PermissionItem> items,
    RolesL10n l10n,
  ) {
    if (!state.hasActiveFilter) {
      return items;
    }

    return [
      for (final permission in items)
        if (_matches(permission, l10n)) permission,
    ];
  }

  bool _matches(PermissionItem permission, RolesL10n l10n) {
    // Filter براساس saved state است، نه draft.
    final saved = _effectiveIds(
      state.baselinePermissionIds,
    ).contains(permission.id);

    if (state.filter == PermissionFilter.granted && !saved) {
      return false;
    }

    if (state.filter == PermissionFilter.notGranted && saved) {
      return false;
    }

    if (state.query.isEmpty) {
      return true;
    }

    final haystack = normalizeSearch(
      [
        permission.getPermissionLabel(l10n.lang),
        permission.name,
        permission.getDescription(l10n.lang),
        l10n.actionLabel(permission.action),
        l10n.moduleLabel(permission.category),
      ].join(' '),
    );

    return haystack.contains(state.query);
  }

  bool _setsEqual<T>(Set<T> a, Set<T> b) {
    if (identical(a, b)) {
      return true;
    }

    if (a.length != b.length) {
      return false;
    }

    return a.containsAll(b);
  }
}
