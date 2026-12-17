import 'package:flutter/material.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/network/go_backend_client.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/sync/bloc/temporary_freight_lifecycle_cubit.dart';
import 'package:transit/modules/auth/data/datasource/auth_local_data_source.dart';
import 'package:transit/restart_widget.dart';

/// Call this after [showSignOutDialog] returns `true`.
Future<void> performSignOut(BuildContext context) async {
  // ── Step 1: Clear the auth session from Drift ───────────────────────────
  // We call AuthLocalDataSource directly instead of going through the BLoC
  // because the BLoC lives in a parent BlocProvider (in main.dart) and we
  // cannot close() or reliably emit from it here.
  //
  // After clearAuth(), hasValidSession() in the router redirect returns false,
  // so any GoRouter navigation will redirect to loginPage automatically.
  try {
    if (sl.isRegistered<TemporaryFreightLifecycleCubit>()) {
      sl<TemporaryFreightLifecycleCubit>().setOnline(false);
    }
    if (sl.isRegistered<GoBackendClient>()) {
      try {
        await sl<GoBackendClient>().revokeCurrentSession().timeout(
          const Duration(seconds: 5),
        );
      } catch (_) {
        // Local sign-out still succeeds if the temporary server is offline.
      }
    }
    await sl<AuthLocalDataSource>().clearAuth();
    sl<TenantManager>().clear();
    // Also emit AuthInitialState so any BlocBuilder listening to AuthBloc
    // reacts immediately (optional but keeps UI consistent).
    // context.read<AuthBloc>().add(LogoutEvent());
  } catch (e) {
    debugPrint('[SignOut] clearAuth failed: $e');
  }

  // ── Step 2: Reset DI — rebuild all singletons fresh ──────────────────────
  // resetDependencies() does: await sl.reset(); await setupDependencies();
  // This recreates AppDatabase, SyncManager, TenantManager, DioClient, and
  // a brand-new AppRouter singleton.
  //
  // ⚠️  IMPORTANT: After this line, sl<AppRouter>() is a NEW object.
  //     The GoRouter instance that MaterialApp.router is currently using
  //     is the OLD one. We must NOT use sl<AppRouter>().router to navigate —
  //     that new router is not wired to the widget tree yet.
  await resetDependencies();

  // ── Step 3: Navigate using the global navigatorKey ───────────────────────
  // `navigatorKey` is declared as a top-level GlobalKey in app_router.dart:
  //
  //   GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  //
  // It is passed to GoRouter(navigatorKey: navigatorKey) and it SURVIVES
  // the DI reset because it is not a GetIt singleton — it is a plain Dart
  // global variable. This means it always points to the live Navigator that
  // Flutter is actually rendering.
  //
  // GoRouter.of(navigatorKey.currentContext!) reads the GoRouter that
  // MaterialApp.router injected into the widget tree — i.e. the OLD router
  // that is still active. Calling .go() on it replaces the whole stack and
  // the router's redirect logic fires, sees no valid session, and lands on
  // loginPage.
  RestartWidget.restartApp();
}
