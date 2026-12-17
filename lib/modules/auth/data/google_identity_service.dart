import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:transit/core/constants/constants.dart';
import 'package:transit/core/logger/app_logger.dart';

import 'desktop_google_oauth.dart';

/// Public server OAuth audiences. Backend secrets remain on the server.
class GoogleIdentityService {
  static const String stagingClientId =
      '424510275369-m7k1gl1tj8c0min34vcf7mnu71o2nvai.apps.googleusercontent.com';
  static const String productionClientId =
      '424510275369-nqd94lfp7ohk0qg7caahh3qcgenvo986.apps.googleusercontent.com';

  static String get clientId =>
      AppConfig.environment == AppEnvironment.production
      ? productionClientId
      : stagingClientId;

  static Future<void>? _initialization;
  static bool _nativeBusy = false;
  Completer<void>? _cancellation;

  /// Cancel desktop loopback or prevent native initialization from launching
  /// a chooser after the app has abandoned the attempt. A visible native
  /// chooser owns its system back/cancel action; never disconnect the account.
  void cancelAuthentication() {
    final cancellation = _cancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
  }

  static Future<void> initialize() => _initialization ??= _initialize();

  static Future<void> _initialize() async {
    try {
      await GoogleSignIn.instance.initialize(serverClientId: clientId);
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<String> authenticateIdToken() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
      final oauth = DesktopGoogleOAuth();
      final cancellation = Completer<void>();
      _cancellation = cancellation;
      try {
        return (await oauth.authorize(drive: false, cancellation: cancellation.future)).idToken;
      } on DesktopGoogleOAuthFailure catch (e) {
        AppLogger.warning(
          'Google desktop identity failed',
          meta: {'reason': e.code},
        );
        throw GoogleIdentityFailure(e.code);
      } finally {
        if (identical(_cancellation, cancellation)) {
          _cancellation = null;
        }
        oauth.close();
      }
    }
    // Prevent a second native chooser while the first system UI is unwinding.
    if (_nativeBusy) throw const GoogleIdentityFailure('busy');
    _nativeBusy = true;
    final cancellation = Completer<void>();
    _cancellation = cancellation;
    void checkCancelled() {
      if (cancellation.isCompleted) {
        throw const GoogleIdentityFailure('canceled');
      }
    }
    var stage = 'initialize';
    try {
      await initialize();
      checkCancelled();
      stage = 'authenticate';
      final signIn = GoogleSignIn.instance;
      if (!signIn.supportsAuthenticate()) {
        throw const GoogleIdentityFailure('platform');
      }
      final account = await signIn.authenticate();
      checkCancelled();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const GoogleIdentityFailure('missing_token');
      }
      return token;
    } on GoogleSignInException catch (e) {
      AppLogger.warning(
        'Google native identity failed',
        meta: {'stage': stage, 'reason': e.code.name},
      );
      throw GoogleIdentityFailure(e.code.name);
    } on GoogleIdentityFailure catch (e) {
      AppLogger.warning(
        'Google native identity failed',
        meta: {'stage': stage, 'reason': e.reason},
      );
      rethrow;
    } finally {
      if (identical(_cancellation, cancellation)) _cancellation = null;
      _nativeBusy = false;
    }
  }
}

class GoogleIdentityFailure implements Exception {
  const GoogleIdentityFailure(this.reason);
  final String reason;
}
