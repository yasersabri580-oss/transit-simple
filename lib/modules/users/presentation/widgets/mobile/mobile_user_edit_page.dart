import 'package:transit/core/permissions/permission_widgets.dart';
// lib/modules/users/presentation/pages/mobile_user_edit_page.dart
//
// ARB keys to add:
//   user_edit_details_tab       → "Details" / "مشخصات" / "مشخصات"
//   user_edit_permissions_tab   → "Permissions" / "دسترسی‌ها" / "اجازې"
//
// GoRouter – add to AppRouter:
//   static const String userEditMobilePage = '/settings/users/edit';
//
//   GoRoute(
//     path: AppRouter.userEditMobilePage,
//     builder: (context, state) =>
//         MobileUserEditPage(
//           userUuid: state.uri.queryParameters['userUuid']!,
//         ),
//   ),
//
// Navigate from user card:
//   context.push(AppRouter.userEditMobileLocation(user.syncUuid!));

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/locale/language_cubit.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/modules/users/accessibility/domain/entities/role_permission_entity.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_bloc.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_event.dart';
import 'package:transit/modules/users/accessibility/presentation/bloc/accessibility_state.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_bloc.dart';
import 'package:transit/modules/users/presentation/bloc/UI/ui_event.dart';
import 'package:transit/modules/users/presentation/bloc/user_bloc.dart';
import 'package:transit/modules/users/presentation/widgets/permission_strings.dart';
import 'package:transit/modules/users/presentation/widgets/permissions_matrix.dart';
import 'package:transit/modules/users/presentation/widgets/permissions_toolbar.dart';
import 'package:transit/modules/users/presentation/widgets/role_permissions_controller.dart';
import 'package:transit/modules/users/presentation/widgets/selected_user_header.dart';
import 'package:transit/modules/users/presentation/widgets/user_form_widget.dart';

// ── L10n extension (mobile-only strings) ─────────────────────────────────────

extension _MobileL10n on RolesL10n {
  /// Tab label – User details form.
  String get detailsTab => switch (lang) {
    'fa' => 'مشخصات',
    'ps' => 'مشخصات',
    _ => 'Details',
  };

  /// Tab label – Permissions matrix.
  String get permissionsTab => switch (lang) {
    'fa' => 'دسترسی‌ها',
    'ps' => 'اجازې',
    _ => 'Permissions',
  };

  /// Empty state when user has no role assigned yet.
  String get noRoleHint => switch (lang) {
    'fa' =>
      'نقشی اختصاص داده نشده.\nبرای ویرایش دسترسی‌ها روی «ویرایش نقش‌ها» ضربه بزنید.',
    'ps' =>
      'هیڅ رول نه دی ټاکل شوی.\nد لاسرسیو سمولو لپاره «رولونه سمول» کېکاږئ.',
    _ =>
      'No role assigned.\nTap "Edit roles" to assign one and unlock permissions.',
  };
}

// ── Page ─────────────────────────────────────────────────────────────────────

class MobileUserEditPage extends StatefulWidget {
  final String userUuid;

  const MobileUserEditPage({super.key, required this.userUuid});

  @override
  State<MobileUserEditPage> createState() => _MobileUserEditPageState();
}

class _MobileUserEditPageState extends State<MobileUserEditPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  UserUIBloc? _userUiBloc;
  bool _discardConfirmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _userUiBloc ??= context.read<UserUIBloc>();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Defer BLoC calls until the widget is in the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initEditState();
      _ensureDataLoaded();
    });
  }

  /// Puts UserUIBloc into "editing this user" mode so SelectedUserHeader
  /// and the desktop permission matrix (if visible) react correctly.
  ///
  /// NOTE: _onEditUser in UserUIBloc toggles isEditingUser
  ///   (isEditingUser: !state.isEditingUser).
  /// Mobile calls it once here (false → true) and once in dispose (true → false).
  void _initEditState() {
    final roleTag = context.read<AccessibilityBloc>().state.getUserRoleTag(
      widget.userUuid,
    );
    context.read<UserUIBloc>().add(
      EditUserEvent(widget.userUuid, roleTag?.role.syncUuid),
    );
  }

  /// Loads accessibility data only when it hasn't been loaded yet
  /// (e.g., when opening the edit page directly on mobile without
  /// visiting the desktop users screen first).
  void _ensureDataLoaded() {
    final a = context.read<AccessibilityBloc>();
    if (a.state.allLoaded) return;
    a
      ..add(const LoadPermissionsEvent())
      ..add(const LoadRolesEvent())
      ..add(const LoadRolesPermissionsEvent())
      ..add(GetUserRolesEvent(widget.userUuid));
  }

  @override
  void dispose() {
    _tabController.dispose();
    final userUiBloc = _userUiBloc;
    if (userUiBloc != null && !userUiBloc.isClosed) {
      userUiBloc.add(EditUserEvent(null, null));
    }
    super.dispose();
  }

  /// Asks the user to confirm before discarding unsaved permission changes.
  Future<bool> _confirmDiscard(RolesL10n l10n) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.select(
      (LanguageCubit c) => c.state.locale.languageCode,
    );
    final l10n = RolesL10n(lang);

    // Only the name; rebuilds only if the name changes.
    final userName = context.select(
      (UserBloc b) => b.state.getUserByUuid(widget.userUuid)?.name ?? '…',
    );

    return ValueListenableBuilder<bool>(
      valueListenable: PermissionEditGuard.hasUnsavedChanges,
      builder: (context, dirty, _) => PopScope(
        canPop: !dirty || _discardConfirmed,
        onPopInvoked: (didPop) async {
          if (didPop || !dirty) return;
          if (await _confirmDiscard(l10n) && mounted) {
            setState(() => _discardConfirmed = true);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) Navigator.of(context).pop();
            });
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(userName),
            centerTitle: false,
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(
                  icon: const Icon(Icons.person_outline_rounded),
                  text: l10n.detailsTab,
                ),
                Tab(
                  icon: const Icon(Icons.shield_outlined),
                  text: l10n.permissionsTab,
                ),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _DetailsTab(userUuid: widget.userUuid),
              _PermissionsTab(userUuid: widget.userUuid, l10n: l10n),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tab 1 – User details ──────────────────────────────────────────────────────

class _DetailsTab extends StatelessWidget {
  final String userUuid;

  const _DetailsTab({required this.userUuid});

  @override
  Widget build(BuildContext context) {
    final user = context.select(
      (UserBloc b) => b.state.getUserByUuid(userUuid),
    );

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      // Extra bottom padding so the save button in the form clears the nav bar.
      padding: const EdgeInsets.only(bottom: 32),
      child: UserFormWidget(
        user: user,
        tenantId: sl<TenantManager>().tenant?.id ?? -1,
      ),
    );
  }
}

// ── Tab 2 – Permissions ───────────────────────────────────────────────────────

/// Selects the current role directly from AccessibilityBloc (not UserUIBloc).
/// When the user changes their role via SelectedUserHeader → _RolePickerDialog,
/// AccessibilityBloc emits a new state and the BlocSelector here rebuilds
/// automatically with the new roleId, which creates a fresh _PermissionsEditor
/// (keyed by roleId) with a clean cubit.
class _PermissionsTab extends StatelessWidget {
  final String userUuid;
  final RolesL10n l10n;

  const _PermissionsTab({required this.userUuid, required this.l10n});

  @override
  Widget build(BuildContext context) {
    // Wait for all four data sets to be ready.
    return BlocSelector<AccessibilityBloc, AccessibilityState, bool>(
      selector: (s) => s.allLoaded,
      builder: (context, allLoaded) {
        if (!allLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        // Derive current role id from the live AccessibilityBloc state.
        return BlocSelector<AccessibilityBloc, AccessibilityState, String?>(
          selector: (s) {
            try {
              return s.getUserRoleTag(userUuid)?.role.syncUuid;
            } catch (_) {
              // getUserRoleTag throws StateError if role is not found in roles list.
              return null;
            }
          },
          builder: (context, roleId) {
            if (roleId == null) {
              return _NoRolePrompt(userUuid: userUuid, l10n: l10n);
            }

            // ValueKey forces Flutter to dispose the old editor state and
            // create a fresh one whenever the role changes.
            return _PermissionsEditor(
              key: ValueKey(roleId),
              roleId: roleId,
              userUuid: userUuid,
              l10n: l10n,
            );
          },
        );
      },
    );
  }
}

// ── Empty state – no role assigned ───────────────────────────────────────────

class _NoRolePrompt extends StatelessWidget {
  final String userUuid;
  final RolesL10n l10n;

  const _NoRolePrompt({required this.userUuid, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final accessState = context.watch<AccessibilityBloc>().state;
    final user = context.select(
      (UserBloc b) => b.state.getUserByUuid(userUuid),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Still show the header with "Edit roles" button so the user can
        // assign a role without leaving the page.
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SelectedUserHeader(
            user: user,
            l10n: l10n,
            compact: true,
            availableRoles: accessState.roles
                .where(
                  (role) => role.tenantId == sl<TenantManager>().tenant?.id,
                )
                .toList(),
            // Non-null to enable the "Edit roles" button.
            // Role saving is handled inside SelectedUserHeader → AccessibilityBloc.
            onRolesChanged: (_) {},
          ),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 56,
                    color: cs.onSurfaceVariant.withOpacity(0.35),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noRoleHint,
                    textAlign: TextAlign.center,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Permission editor (one per roleId) ───────────────────────────────────────

/// Owns a [RolePermissionsEditorCubit] whose lifetime is tied to this widget.
/// Destroyed and re-created whenever [roleId] changes (via the ValueKey above).
class _PermissionsEditor extends StatefulWidget {
  final String roleId;
  final String userUuid;
  final RolesL10n l10n;

  const _PermissionsEditor({
    super.key,
    required this.roleId,
    required this.userUuid,
    required this.l10n,
  });

  @override
  State<_PermissionsEditor> createState() => _PermissionsEditorState();
}

class _PermissionsEditorState extends State<_PermissionsEditor> {
  late final RolePermissionsEditorCubit _cubit;
  StreamSubscription<RolePermissionsEditorState>? _dirtySub;
  StreamSubscription<AccessibilityState>? _accessSub;

  @override
  void initState() {
    super.initState();

    _cubit = RolePermissionsEditorCubit(
      roleUuid: widget.roleId,
      authorizationRevision: sl<TenantManager>().authorizationRevision,
    );

    // Seed the draft from the current server snapshot.
    final accessBloc = context.read<AccessibilityBloc>();
    _cubit.syncSavedPermissions(
      (sl<TenantManager>().permissionIdsForRole(widget.roleId) ??
          serverGrantedIds(accessBloc.state, widget.roleId)),
    );

    // Keep baseline in sync with server updates (post-save refreshes, watch).
    _accessSub = accessBloc.stream.listen((s) {
      _cubit.syncSavedPermissions(
        (sl<TenantManager>().permissionIdsForRole(widget.roleId) ??
            serverGrantedIds(s, widget.roleId)),
        authorizationRevision: sl<TenantManager>().authorizationRevision,
      );
    });
    sl<TenantManager>().addListener(_snapshotChanged);

    // Drive the global unsaved-changes guard (read by PopScope in the page).
    _dirtySub = _cubit.stream.listen((s) {
      PermissionEditGuard.hasUnsavedChanges.value = s.isDirty;
    });
  }

  @override
  void dispose() {
    sl<TenantManager>().removeListener(_snapshotChanged);
    _dirtySub?.cancel();
    _accessSub?.cancel();
    _cubit.close();
    // The page listens to the guard; notify after its element is torn down.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PermissionEditGuard.hasUnsavedChanges.value = false;
    });
    super.dispose();
  }

  void _snapshotChanged() {
    if (!mounted || _cubit.isClosed) return;
    _cubit.syncSavedPermissions(
      (sl<TenantManager>().permissionIdsForRole(widget.roleId) ??
          serverGrantedIds(
            context.read<AccessibilityBloc>().state,
            widget.roleId,
          )),
      authorizationRevision: sl<TenantManager>().authorizationRevision,
    );
  }

  Future<void> _save() async {
    if (!canAccess(context, 'permission.manage')) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(widget.l10n.confirmSharedRole),
        content: Text(widget.l10n.sharedRoleWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.l10n.save),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !mounted ||
        !canAccess(context, 'permission.manage'))
      return;
    final editor = _cubit.state;
    if (!editor.isDirty || editor.isSaving) return;
    // Wait for the authoritative snapshot before another batch. The previous
    // ACK may have arrived while connectivity disappeared.
    if (sl<TenantManager>().authorizationRevision <
        (editor.authorizationRevision ?? 0)) {
      return;
    }

    final bloc = context.read<AccessibilityBloc>();
    final snapshot = bloc.state; // snapshot before we start dispatching
    final tenantId = sl<TenantManager>().tenant?.id ?? -1;
    if (tenantId <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.l10n.saveFailed)));
      return;
    }

    final toAdd = <RolePermissionEntity>[
      for (final id in editor.idsToGrant)
        RolePermissionEntity(
          tenantId: tenantId,
          roleSyncUuid: widget.roleId,
          permissionId: id,
          syncUuid: '',
          syncStatus: 'pending',
          syncAction: 'insert',
        ),
    ];
    final toRemove = <String>[];
    for (final id in editor.idsToRevoke) {
      for (final rp in snapshot.rolePermissions) {
        if (rp.roleSyncUuid == widget.roleId &&
            rp.permissionId == id &&
            rp.deletedAt == null) {
          toRemove.add(rp.syncUuid);
          break;
        }
      }
    }

    _cubit.savingStarted();
    final completion = Completer<bool>();
    bloc.add(
      AssignOrRemovePermissionToRoleEvent(
        toAdd,
        toRemove,
        completion: completion,
        expectedRevision: editor.authorizationRevision,
      ),
    );
    final saved = await completion.future;
    if (!mounted || _cubit.isClosed) return;
    if (saved) {
      _cubit.savingSucceeded(
        authorizationRevision:
            context.read<AccessibilityBloc>().state.permissionCommitRevision ??
            sl<TenantManager>().authorizationRevision,
      );
    } else {
      _cubit.savingFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select(
      (UserBloc b) => b.state.getUserByUuid(widget.userUuid),
    );

    // watch: rebuilds when rolePermissions or roles change (e.g. after save).
    final accessState = context.watch<AccessibilityBloc>().state;

    final roleTag = accessState.getUserRoleTag(widget.userUuid);
    final items = buildRolePermissionItems(accessState, widget.roleId);
    _cubit.configureCatalog(items);

    // Provide the cubit to all children (PermissionsMatrixTable,
    // PermissionsToolbar, PermissionsSaveBar all read it).
    //
    // Layout: the user header + toolbar live in a NestedScrollView's
    // headerSliverBuilder instead of a fixed Column. That means they
    // scroll away naturally as the user scrolls down through the matrix,
    // and the matrix's `body` region gets the full remaining, *bounded*
    // height it needs to lay out and scroll properly on small screens.
    // Scrolling back up brings the header/toolbar back into view.
    //
    // NOTE: this only works cleanly if PermissionsMatrixTable's own
    // vertical scrollable does NOT use its own explicit ScrollController —
    // it should rely on the PrimaryScrollController that NestedScrollView
    // hands down to its body, the same way a plain ListView/CustomScrollView
    // would. If PermissionsMatrixTable already passes its own controller
    // to its scroll view, share that file and we'll wire it up instead.
    return BlocProvider.value(
      value: _cubit,
      child: Column(
        children: [
          Expanded(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                // ── User header ───────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: SelectedUserHeader(
                      user: user,
                      l10n: widget.l10n,
                      compact: true,
                      assignedRole: roleTag,
                      selectedRoleId: widget.roleId,
                      availableRoles: accessState.roles
                          .where(
                            (role) =>
                                role.tenantId == sl<TenantManager>().tenant?.id,
                          )
                          .toList(),
                      onRolesChanged: (_) {
                        // Role saving is handled inside SelectedUserHeader via
                        // AccessibilityBloc. The BlocSelector in _PermissionsTab
                        // reacts to the state change and swaps to the new editor.
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      widget.l10n.sharedRoleWarning,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),

                // ── Search + filter toolbar ─────────────────────────────
                // Automatically shows the stacked (2-row) layout on narrow
                // screens because its breakpoint is 900 px – always
                // triggered on mobile. Scrolls away with the header above
                // once the user starts scrolling the matrix below.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: PermissionsToolbar(l10n: widget.l10n, items: items),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 6)),
              ],

              // ── Permission matrix ───────────────────────────────────────
              // NestedScrollView gives this the full remaining, bounded
              // height (viewport minus whatever of the header is still
              // visible), so the table's internal scroll/tile layout has
              // real room instead of being squeezed by the fixed header.
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: PermissionsMatrixTable(roleId: widget.roleId),
              ),
            ),
          ),

          // ── Save bar ───────────────────────────────────────────────────
          // Kept outside the NestedScrollView so it always stays pinned
          // above the nav bar, regardless of scroll position.
          Padding(
            padding: const EdgeInsets.all(12),
            child: PermissionsSaveBar(l10n: widget.l10n, onSave: _save),
          ),
        ],
      ),
    );
  }
}
