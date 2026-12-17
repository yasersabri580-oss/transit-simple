import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

abstract interface class AppLockStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class SecureAppLockStorage implements AppLockStorage {
  const SecureAppLockStorage();
  static const _storage = FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

abstract interface class AppLockBiometrics {
  Future<bool> available();
  Future<bool> authenticate(String reason);
}

class NativeAppLockBiometrics implements AppLockBiometrics {
  final _auth = LocalAuthentication();
  @override
  Future<bool> available() async {
    try {
      return await _auth.isDeviceSupported() &&
          await _auth.canCheckBiometrics &&
          (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: false,
      );
    } catch (_) {
      return false;
    }
  }
}

class AppLockState {
  const AppLockState({
    this.ready = false,
    this.enabled = false,
    this.locked = true,
    this.biometric = false,
    this.allowCapture = false,
    this.timeoutSeconds = 30,
    this.failures = 0,
    this.blockedUntil,
    this.busy = false,
    this.error = false,
  });
  final bool ready, enabled, locked, biometric, allowCapture, busy, error;
  final int timeoutSeconds, failures;
  final DateTime? blockedUntil;
}

/// Only the platform secure vault contains the salted slow verifier and attempt
/// state. SQLite, preferences, telemetry and business-data encryption are absent.
class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit({
    AppLockStorage? storage,
    AppLockBiometrics? biometrics,
    DateTime Function()? now,
  }) : storage = storage ?? const SecureAppLockStorage(),
       biometrics = biometrics ?? NativeAppLockBiometrics(),
       now = now ?? DateTime.now,
       super(const AppLockState());
  final AppLockStorage storage;
  final AppLockBiometrics biometrics;
  final DateTime Function() now;
  String? _scope;
  Map<String, dynamic> _record = {};
  int _generation = 0;
  int _backgroundRevision = 0;
  bool _attempting = false;
  DateTime? _backgroundAt, _verifiedAt, _recoveryUntil;
  Timer? _timer;
  static const iterations = 600000;
  String _key(String scope) =>
      'transit-simple.app-lock.v1.${base64Url.encode(utf8.encode(scope))}';
  bool _validPin(String value) => RegExp(r'^\d{6}$').hasMatch(value);
  void _publish({bool? locked, bool busy = false, bool error = false}) {
    if (isClosed) return;
    emit(
      AppLockState(
        ready: true,
        enabled: _record['enabled'] == true,
        locked: locked ?? state.locked,
        biometric: _record['biometric'] == true,
        allowCapture: _record['allowCapture'] == true,
        timeoutSeconds: (_record['timeout'] as int?) ?? 30,
        failures: (_record['failures'] as int?) ?? 0,
        blockedUntil: DateTime.tryParse('${_record['blockedUntil']}'),
        busy: busy,
        error: error,
      ),
    );
  }

  Future<void> bind(String? scope) async {
    if (_scope == scope && state.ready && !state.error) return;
    final generation = ++_generation;
    _scope = scope;
    _record = {};
    _verifiedAt = null;
    _recoveryUntil = null;
    _backgroundAt = null;
    _timer?.cancel();
    emit(const AppLockState());
    if (scope == null) {
      _publish(locked: false);
      return;
    }
    try {
      final data = await storage.read(_key(scope));
      if (isClosed || generation != _generation) return;
      if (data != null) {
        _record = Map<String, dynamic>.from(jsonDecode(data) as Map);
        if (_record['enabled'] == true &&
            (_record['salt'] == null || _record['verifier'] == null))
          throw StateError('invalid_verifier');
      }
      _publish(locked: _record['enabled'] == true);
    } catch (_) {
      if (generation == _generation) _publish(locked: true, error: true);
    }
  }

  Future<void> _save(
    Map<String, dynamic> value,
    String scope,
    int generation,
  ) async {
    await storage.write(_key(scope), jsonEncode(value));
    if (generation != _generation || scope != _scope)
      throw StateError('scope_changed');
    _record = value;
  }

  Future<List<int>> _derive(String pin, List<int> salt) =>
      Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256)
          .deriveKeyFromPassword(password: pin, nonce: salt)
          .then((key) => key.extractBytes());
  bool _equal(List<int> a, List<int> b) {
    var diff = a.length ^ b.length;
    for (var i = 0; i < a.length && i < b.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  Future<void> setPin(String pin, String confirmation) async {
    if (!_validPin(pin) ||
        pin != confirmation ||
        _scope == null ||
        !state.ready ||
        state.error ||
        _attempting ||
        state.locked &&
            state.enabled &&
            !(_recoveryUntil?.isAfter(now()) == true))
      throw StateError('pin_not_authorized');
    final scope = _scope!, generation = _generation;
    final backgroundRevision = _backgroundRevision;
    _attempting = true;
    _publish(busy: true);
    try {
      final random = Random.secure(),
          salt = List<int>.generate(32, (_) => random.nextInt(256));
      final verifier = await _derive(pin, salt);
      final updated = {
        ..._record,
        'enabled': true,
        'salt': base64Encode(salt),
        'verifier': base64Encode(verifier),
        'iterations': iterations,
        'timeout': _record['timeout'] ?? 30,
        'failures': 0,
        'blockedUntil': null,
      };
      await _save(updated, scope, generation);
      _verifiedAt = now();
      _recoveryUntil = null;
      _publish(
        locked:
            _backgroundAt != null ||
            backgroundRevision != _backgroundRevision && state.locked,
      );
    } finally {
      _attempting = false;
      if (generation == _generation && state.busy) _publish();
    }
  }

  Future<bool> unlockPin(String pin) async {
    if (!_validPin(pin) ||
        !state.ready ||
        !state.enabled ||
        state.error ||
        _attempting ||
        _scope == null)
      return false;
    if (state.blockedUntil?.isAfter(now()) == true) return false;
    final scope = _scope!, generation = _generation;
    final backgroundRevision = _backgroundRevision;
    _attempting = true;
    _publish(busy: true);
    try {
      // Reserve a failed attempt durably before the expensive verification.
      // Terminating/restarting the process cannot reset or evade the throttle.
      final failures = state.failures + 1;
      final seconds = failures < 5
          ? 0
          : min(900, 30 * pow(2, min(5, failures - 5)).toInt());
      await _save(
        {
          ..._record,
          'failures': failures,
          'blockedUntil': seconds == 0
              ? null
              : now().add(Duration(seconds: seconds)).toUtc().toIso8601String(),
        },
        scope,
        generation,
      );
      if (_record['iterations'] != iterations)
        throw StateError('unsupported_verifier');
      final derived = await _derive(
        pin,
        base64Decode(_record['salt'] as String),
      );
      if (generation != _generation) return false;
      if (!_equal(derived, base64Decode(_record['verifier'] as String))) {
        _publish();
        return false;
      }
      await _save(
        {..._record, 'failures': 0, 'blockedUntil': null},
        scope,
        generation,
      );
      _verifiedAt = now();
      final remainedLocked =
          backgroundRevision != _backgroundRevision && state.locked;
      _publish(locked: remainedLocked);
      return true;
    } catch (_) {
      if (generation == _generation) _publish(locked: true, error: true);
      return false;
    } finally {
      _attempting = false;
      if (generation == _generation && state.busy) _publish();
    }
  }

  Future<bool> unlockBiometric(
    String reason, {
    bool recoveryOnly = false,
  }) async {
    if (!state.ready ||
        !state.enabled ||
        !state.biometric ||
        state.error ||
        _attempting ||
        _scope == null)
      return false;
    final scope = _scope!, generation = _generation;
    _attempting = true;
    _publish(busy: true);
    try {
      if (!await biometrics.available() ||
          !await biometrics.authenticate(reason) ||
          generation != _generation)
        return false;
      await _save(
        {..._record, 'failures': 0, 'blockedUntil': null},
        scope,
        generation,
      );
      _verifiedAt = now();
      _backgroundAt = null;
      if (recoveryOnly) _recoveryUntil = now().add(const Duration(minutes: 1));
      _publish(locked: recoveryOnly ? state.locked : false);
      return true;
    } catch (_) {
      return false;
    } finally {
      _attempting = false;
      if (generation == _generation) _publish();
    }
  }

  Future<void> configure({
    bool? biometric,
    bool? allowCapture,
    int? timeoutSeconds,
    bool disable = false,
  }) async {
    if (_scope == null ||
        !state.ready ||
        state.locked ||
        state.error ||
        _attempting)
      throw StateError('locked');
    if (disable &&
        (_verifiedAt == null ||
            now().difference(_verifiedAt!) > const Duration(seconds: 30)))
      throw StateError('fresh_unlock_required');
    if (timeoutSeconds != null && ![0, 30, 60, 300].contains(timeoutSeconds))
      throw ArgumentError('timeout');
    final scope = _scope!, generation = _generation;
    _attempting = true;
    _publish(busy: true);
    try {
    if (biometric == true &&
        (!await biometrics.available() ||
            !await biometrics.authenticate('Transit Simple')))
      throw StateError('biometric_unavailable');
    await _save(
      {
        ..._record,
        if (biometric != null) 'biometric': biometric,
        if (allowCapture != null) 'allowCapture': allowCapture,
        if (timeoutSeconds != null) 'timeout': timeoutSeconds,
        if (disable) ...{
          'enabled': false,
          'biometric': false,
          'salt': null,
          'verifier': null,
        },
      },
      scope,
      generation,
    );
    _publish(locked: disable ? false : state.locked);
    } finally {
      _attempting = false;
      if (generation == _generation && state.busy) _publish();
    }
  }

  /// Called only after fresh backend credential verification for this exact
  /// scope. This never reads/writes/deletes a business-data database.
  void acceptReauthentication(String scope) {
    if (scope != _scope || !state.ready) throw StateError('scope_changed');
    _recoveryUntil = now().add(const Duration(minutes: 1));
    _publish(error: false);
  }

  void background() {
    _backgroundRevision++;
    _backgroundAt ??= now();
    if (!state.ready || !state.enabled) return;
    _timer?.cancel();
    if (state.timeoutSeconds == 0) {
      lock();
      return;
    }
    _timer = Timer(Duration(seconds: state.timeoutSeconds), lock);
  }

  void foreground() {
    _timer?.cancel();
    if (state.enabled &&
        _backgroundAt != null &&
        now().difference(_backgroundAt!) >=
            Duration(seconds: state.timeoutSeconds))
      lock();
    _backgroundAt = null;
  }

  void lock() {
    _timer?.cancel();
    _verifiedAt = null;
    if (state.enabled) _publish(locked: true);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
