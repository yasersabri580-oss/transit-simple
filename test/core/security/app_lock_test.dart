@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/security/app_lock_cubit.dart';

class Vault implements AppLockStorage {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

class Biometrics implements AppLockBiometrics {
  bool supported = true, accepted = true;
  @override
  Future<bool> available() async => supported;
  @override
  Future<bool> authenticate(String reason) async => accepted;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Vault storage;
  late Biometrics bio;
  late AppLockCubit lock;
  var now = DateTime(2026, 11, 13);
  setUp(() async {
    now = DateTime(2026, 11, 13);
    storage = Vault();
    bio = Biometrics();
    lock = AppLockCubit(storage: storage, biometrics: bio, now: () => now);
    await lock.bind('tenant-a:user-a');
  });
  tearDown(() async {
    await lock.close();
  });
  Future<void> enable() => lock.setPin('123456', '123456');
  test('opt-in, six digits, slow salted secure verifier and disable', () async {
    expect(lock.state.enabled, false);
    await expectLater(lock.setPin('12345', '12345'), throwsStateError);
    await expectLater(lock.setPin('123456', '654321'), throwsStateError);
    await enable();
    expect(lock.state.enabled, true);
    expect(lock.state.locked, false);
    expect(lock.state.timeoutSeconds, 30);
    final raw = storage.values.values.single;
    expect(raw, isNot(contains('123456')));
    final data = jsonDecode(raw) as Map;
    expect(data['iterations'], 600000);
    expect(base64Decode(data['salt'] as String), hasLength(32));
    expect(base64Decode(data['verifier'] as String), hasLength(32));
    await lock.configure(disable: true);
    expect(lock.state.enabled, false);
    expect(jsonDecode(storage.values.values.single)['verifier'], null);
  });
  test(
    'incorrect/correct PIN offline, persisted throttle and restart',
    () async {
      await enable();
      lock.lock();
      for (var i = 0; i < 5; i++) {
        expect(await lock.unlockPin('654321'), false);
      }
      expect(lock.state.failures, 5);
      expect(lock.state.blockedUntil!.isAfter(now), true);
      expect(await lock.unlockPin('123456'), false);
      final restarted = AppLockCubit(
        storage: storage,
        biometrics: bio,
        now: () => now,
      );
      addTearDown(restarted.close);
      await restarted.bind('tenant-a:user-a');
      expect(restarted.state.locked, true);
      expect(await restarted.unlockPin('123456'), false);
      now = now.add(const Duration(seconds: 31));
      expect(await restarted.unlockPin('123456'), true);
      expect(restarted.state.failures, 0);
    },
  );
  test(
    'timeout, immediate locking and tabs without lifecycle changes',
    () async {
      await enable();
      expect(lock.state.locked, false);
      lock.background();
      now = now.add(const Duration(seconds: 29));
      lock.foreground();
      expect(lock.state.locked, false);
      lock.background();
      now = now.add(const Duration(seconds: 31));
      lock.foreground();
      expect(lock.state.locked, true);
      expect(await lock.unlockPin('123456'), true);
      await lock.configure(timeoutSeconds: 0);
      lock.background();
      expect(lock.state.locked, true);
    },
  );
  test(
    'unsupported, missing enrollment and canceled biometrics fail closed',
    () async {
      await enable();
      bio.supported = false;
      await expectLater(lock.configure(biometric: true), throwsStateError);
      expect(lock.state.biometric, false);
      bio.supported = true;
      await lock.configure(biometric: true);
      lock.lock();
      bio.accepted = false;
      expect(await lock.unlockBiometric('Unlock'), false);
      expect(lock.state.locked, true);
      bio.accepted = true;
      bio.supported = false;
      expect(await lock.unlockBiometric('Unlock'), false);
      bio.supported = true;
      expect(await lock.unlockBiometric('Unlock'), true);
    },
  );
  test(
    'fresh recovery requires new confirmed PIN and invalidates old verifier',
    () async {
      await enable();
      lock.lock();
      await expectLater(lock.setPin('654321', '654321'), throwsStateError);
      expect(
        () => lock.acceptReauthentication('other-scope'),
        throwsStateError,
      );
      lock.acceptReauthentication('tenant-a:user-a');
      expect(lock.state.locked, true);
      await lock.setPin('654321', '654321');
      lock.lock();
      expect(await lock.unlockPin('123456'), false);
      expect(await lock.unlockPin('654321'), true);
    },
  );
  test(
    'trusted offline biometric permits reset without exposing data first',
    () async {
      await enable();
      await lock.configure(biometric: true);
      lock.lock();
      expect(await lock.unlockBiometric('Reset', recoveryOnly: true), true);
      expect(lock.state.locked, true);
      await lock.setPin('654321', '654321');
      expect(lock.state.locked, false);
    },
  );
  test('multi-user/tenant isolation and cold-start locking', () async {
    await enable();
    await lock.bind('tenant-b:user-a');
    expect(lock.state.enabled, false);
    await lock.bind('tenant-a:user-b');
    expect(lock.state.enabled, false);
    await lock.bind('tenant-a:user-a');
    expect(lock.state.enabled, true);
    expect(lock.state.locked, true);
    await lock.bind(null);
    expect(await lock.unlockPin('123456'), false);
  });
  test('screen capture preference persists per user and defaults protected', () async {
    await enable();
    expect(lock.state.allowCapture, false);
    await lock.configure(allowCapture: true);
    expect(lock.state.allowCapture, true);
    lock.lock();
    final restarted = AppLockCubit(
      storage: storage,
      biometrics: bio,
      now: () => now,
    );
    addTearDown(restarted.close);
    await restarted.bind('tenant-a:user-a');
    expect(restarted.state.allowCapture, true);
    expect(restarted.state.locked, true);
    await restarted.bind('tenant-b:user-a');
    expect(restarted.state.allowCapture, false);
  });
  test(
    'expired recovery and simultaneous attempts cannot bypass lock',
    () async {
      await enable();
      lock.lock();
      lock.acceptReauthentication('tenant-a:user-a');
      now = now.add(const Duration(minutes: 2));
      await expectLater(lock.setPin('654321', '654321'), throwsStateError);
      final first = lock.unlockPin('654321');
      expect(await lock.unlockPin('123456'), false);
      expect(await first, false);
      expect(lock.state.locked, true);
    },
  );
}
