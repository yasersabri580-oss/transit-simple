import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:transit/core/constants/constants.dart';
import 'package:transit/core/logger/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';

import 'desktop_google_callback_page.dart';

class DesktopGoogleTokens {
  const DesktopGoogleTokens({
    required this.clientId,
    required this.idToken,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.subject,
    required this.email,
  });

  final String clientId;
  final String idToken;
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;
  final String subject;
  final String email;
}

class DesktopGoogleOAuthFailure implements Exception {
  const DesktopGoogleOAuthFailure(this.code);
  final String code;
}

/// Installed-app OAuth: external browser, loopback redirect, state and PKCE.
/// No client secret or Google token is sent through the Transity backend.
class DesktopGoogleOAuth {
  DesktopGoogleOAuth({http.Client? client, Future<bool> Function(Uri)? launch})
    : _client = client ?? http.Client(),
      _launch = launch ?? _openBrowser;

  final http.Client _client;
  final Future<bool> Function(Uri) _launch;
  static final _random = Random.secure();
  static const _tokenEndpoint = 'https://oauth2.googleapis.com/token';

  static Future<bool> _openBrowser(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  void close() => _client.close();

  static String _randomValue(int byteCount) {
    final bytes = List<int>.generate(byteCount, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  Future<(String, String)> _credentials() async {
    try {
      final response = await _client
          .get(Uri.parse('${AppConfig.baseURl}/auth/google/config'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw const DesktopGoogleOAuthFailure('configuration');
      }
      final document = jsonDecode(response.body) as Map<String, dynamic>;
      final data = document['data'] as Map<String, dynamic>;
      final id = data['desktop_client_id'] as String? ?? '';
      final secret = data['desktop_client_secret'] as String? ?? '';
      if (id.isEmpty ||
          id.length > 255 ||
          !id.endsWith('.apps.googleusercontent.com') ||
          secret.isEmpty ||
          secret.length > 512) {
        throw const DesktopGoogleOAuthFailure('configuration');
      }
      return (id, secret);
    } on DesktopGoogleOAuthFailure {
      rethrow;
    } catch (_) {
      throw const DesktopGoogleOAuthFailure('configuration');
    }
  }

  Future<String> clientId() async => (await _credentials()).$1;

  Future<DesktopGoogleTokens> authorize({
    required bool drive,
    Future<void>? cancellation,
  }) async {
    if (!Platform.isWindows) {
      throw const DesktopGoogleOAuthFailure('platform');
    }
    var cancelled = false;
    if (cancellation != null) {
      unawaited(cancellation.then<void>((_) { cancelled = true; }));
    }
    void checkCancelled() {
      if (cancelled) throw const DesktopGoogleOAuthFailure('canceled');
    }
    Future<T> wait<T>(Future<T> operation) => Future.any<T>([
      operation,
      if (cancellation != null)
        cancellation.then<T>((_) => throw const DesktopGoogleOAuthFailure('canceled')),
    ]);
    final (id, secret) = await wait(_credentials());
    checkCancelled();
    final state = _randomValue(32);
    final nonce = _randomValue(32);
    final verifier = _randomValue(64);
    final challenge = base64UrlEncode(
      sha256.convert(utf8.encode(verifier)).bytes,
    ).replaceAll('=', '');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final callback = Completer<String?>();
    final subscription = server.listen((request) async {
      final validRequest =
          !cancelled && request.method == 'GET' &&
          request.uri.path == '/' &&
          request.connectionInfo?.remoteAddress.isLoopback == true &&
          request.uri.queryParameters['state'] == state;
      if (!validRequest) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
        return;
      }
      final code = request.uri.queryParameters['code'];
      final error = request.uri.queryParameters['error'];
      request.response.headers.contentType = ContentType.html;
      request.response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      request.response.headers.set('Referrer-Policy', 'no-referrer');
      request.response.write(
        DesktopGoogleCallbackPage.render(
          authorized: code != null && code.isNotEmpty && error == null,
          locale: DesktopGoogleCallbackPage.systemLocale(),
        ),
      );
      await request.response.close();
      if (callback.isCompleted) return;
      callback.complete(
        error != null || code == null || code.isEmpty ? null : code,
      );
    });
    final redirect = 'http://127.0.0.1:${server.port}';
    final authorization =
        Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
          'client_id': id,
          'redirect_uri': redirect,
          'response_type': 'code',
          'scope': drive
              ? 'openid email https://www.googleapis.com/auth/drive.file'
              : 'openid email profile',
          'state': state,
          'nonce': nonce,
          'code_challenge': challenge,
          'code_challenge_method': 'S256',
          if (drive) 'access_type': 'offline',
          if (drive) 'prompt': 'consent',
        });
    try {
      checkCancelled();
      if (!await wait(_launch(authorization))) {
        throw const DesktopGoogleOAuthFailure('platform');
      }
      checkCancelled();
      final code = await Future.any<String?>([
        callback.future,
        if (cancellation != null) cancellation.then<String?>((_) => null),
      ]).timeout(const Duration(minutes: 3));
      checkCancelled();
      if (code == null) throw const DesktopGoogleOAuthFailure('canceled');
      final response = await wait(_client
          .post(
            Uri.parse(_tokenEndpoint),
            body: {
              'grant_type': 'authorization_code',
              'client_id': id,
              'client_secret': secret,
              'code': code,
              'redirect_uri': redirect,
              'code_verifier': verifier,
            },
          )
          .timeout(const Duration(seconds: 30)));
      checkCancelled();
      if (response.statusCode != 200) {
        final oauthReason = _safeOAuthError(response.body);
        AppLogger.warning(
          'Google desktop token exchange rejected',
          meta: {'httpStatus': response.statusCode, 'oauthReason': oauthReason},
        );
        throw DesktopGoogleOAuthFailure(
          oauthReason == 'invalid_client' ? 'configuration' : 'authorization',
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final idToken = data['id_token'] as String? ?? '';
      final accessToken = data['access_token'] as String? ?? '';
      final identity = _identityClaims(idToken, id, nonce);
      final expiry = data['expires_in'] as int? ?? 0;
      if (accessToken.isEmpty || expiry <= 0) {
        throw const DesktopGoogleOAuthFailure('authorization');
      }
      return DesktopGoogleTokens(
        clientId: id,
        idToken: idToken,
        accessToken: accessToken,
        refreshToken: data['refresh_token'] as String?,
        expiresAt: DateTime.now().add(Duration(seconds: expiry)),
        subject: identity.$1,
        email: identity.$2,
      );
    } on TimeoutException {
      throw const DesktopGoogleOAuthFailure('canceled');
    } on DesktopGoogleOAuthFailure {
      rethrow;
    } catch (_) {
      throw const DesktopGoogleOAuthFailure('offline');
    } finally {
      await subscription.cancel();
      await server.close(force: true);
    }
  }

  static (String, String) _identityClaims(
    String token,
    String audience,
    String nonce,
  ) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) throw const FormatException();
      final claims =
          jsonDecode(
                utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
              )
              as Map<String, dynamic>;
      final issuer = claims['iss'];
      final subject = claims['sub'] as String? ?? '';
      final email = claims['email'] as String? ?? '';
      if (claims['aud'] != audience ||
          claims['nonce'] != nonce ||
          (issuer != 'accounts.google.com' &&
              issuer != 'https://accounts.google.com') ||
          subject.isEmpty ||
          email.isEmpty ||
          claims['email_verified'] != true ||
          (claims['exp'] as num).toInt() <=
              DateTime.now().millisecondsSinceEpoch ~/ 1000) {
        throw const FormatException();
      }
      return (subject, email);
    } catch (_) {
      AppLogger.warning('Google desktop identity claims rejected');
      throw const DesktopGoogleOAuthFailure('authorization');
    }
  }

  // Never log Google's raw response, descriptions, codes or tokens.
  static String _safeOAuthError(String body) {
    try {
      final value = (jsonDecode(body) as Map)['error'];
      return switch (value) {
        'invalid_client' => 'invalid_client',
        'invalid_grant' => 'invalid_grant',
        'invalid_request' => 'invalid_request',
        'unauthorized_client' => 'unauthorized_client',
        'access_denied' => 'access_denied',
        'server_error' => 'server_error',
        'temporarily_unavailable' => 'temporarily_unavailable',
        _ => 'other',
      };
    } catch (_) {
      return 'unparseable';
    }
  }

  Future<(String, DateTime)> refresh(String id, String refreshToken) async {
    try {
      final (configuredId, secret) = await _credentials();
      if (configuredId != id) {
        throw const DesktopGoogleOAuthFailure('configuration');
      }
      final response = await _client
          .post(
            Uri.parse(_tokenEndpoint),
            body: {
              'grant_type': 'refresh_token',
              'client_id': id,
              'client_secret': secret,
              'refresh_token': refreshToken,
            },
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw const DesktopGoogleOAuthFailure('authorization');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['access_token'] as String? ?? '';
      final expiry = data['expires_in'] as int? ?? 0;
      if (token.isEmpty || expiry <= 0) {
        throw const DesktopGoogleOAuthFailure('authorization');
      }
      return (token, DateTime.now().add(Duration(seconds: expiry)));
    } on DesktopGoogleOAuthFailure {
      rethrow;
    } catch (_) {
      throw const DesktopGoogleOAuthFailure('offline');
    }
  }

  Future<void> revoke(String token) async {
    try {
      final response = await _client
          .post(
            Uri.parse('https://oauth2.googleapis.com/revoke'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {'token': token},
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200 && response.statusCode != 400) {
        throw const DesktopGoogleOAuthFailure('offline');
      }
    } on DesktopGoogleOAuthFailure {
      rethrow;
    } catch (_) {
      throw const DesktopGoogleOAuthFailure('offline');
    }
  }
}
