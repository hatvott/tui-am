import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/biometrics.dart';
import 'package:tuiam/core/secure_store.dart';
import 'package:tuiam/features/lock/lock_controller.dart';
import 'package:tuiam/providers.dart';

ProviderContainer make({required bool hasPin, required FakeBiometrics bio, MemorySecureStore? store}) {
  final c = ProviderContainer(overrides: [
    secureStoreProvider.overrideWithValue(store ?? MemorySecureStore()),
    initialHasPinProvider.overrideWithValue(hasPin),
    biometricsProvider.overrideWithValue(bio),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('lần đầu chưa có mã: bắt đặt mã, kể cả máy không có sinh trắc', () {
    final c = make(hasPin: false, bio: FakeBiometrics(available: false));
    expect(c.read(lockControllerProvider).phase, LockPhase.setup);
  });

  test('đặt mã: nhập 2 lần khớp thì mở; lệch thì làm lại', () async {
    final store = MemorySecureStore();
    final c = make(hasPin: false, bio: FakeBiometrics(), store: store);
    final ctrl = c.read(lockControllerProvider.notifier);
    expect(await ctrl.submitSetupPin('1234'), isFalse);
    expect(ctrl.isConfirmingSetup, isTrue);
    expect(await ctrl.submitSetupPin('1111'), isFalse);
    expect(c.read(lockControllerProvider).mismatch, isTrue);
    expect(c.read(lockControllerProvider).phase, LockPhase.setup);
    expect(await ctrl.submitSetupPin('1234'), isFalse);
    expect(await ctrl.submitSetupPin('1234'), isTrue);
    expect(c.read(lockControllerProvider).phase, LockPhase.unlocked);
    expect(store.data.containsKey('pin_hash'), isTrue);
  });

  Future<ProviderContainer> withPin(FakeBiometrics bio) async {
    final store = MemorySecureStore();
    final setup = make(hasPin: false, bio: bio, store: store);
    final s = setup.read(lockControllerProvider.notifier);
    await s.submitSetupPin('4321');
    await s.submitSetupPin('4321');
    return make(hasPin: true, bio: bio, store: store);
  }

  test('mở app có mã: bắt đầu ở trạng thái khoá; mã đúng mở, sai thì báo còn mấy lần', () async {
    final c = await withPin(FakeBiometrics());
    final ctrl = c.read(lockControllerProvider.notifier);
    expect(c.read(lockControllerProvider).phase, LockPhase.locked);
    expect(await ctrl.submitPin('0000'), isFalse);
    expect(c.read(lockControllerProvider).triesLeft, 4);
    expect(await ctrl.submitPin('4321'), isTrue);
    expect(c.read(lockControllerProvider).phase, LockPhase.unlocked);
  });

  test('có sinh trắc: tự hỏi sinh trắc khi màn khoá hiện, thành công thì mở', () async {
    final bio = FakeBiometrics(available: true, succeeds: true);
    final c = await withPin(bio);
    await c.read(lockControllerProvider.notifier).onLockShown('mở');
    expect(bio.calls, 1);
    expect(c.read(lockControllerProvider).phase, LockPhase.unlocked);
  });

  test('sinh trắc thất bại: vẫn khoá, mã 4 số dự phòng mở được', () async {
    final bio = FakeBiometrics(available: true, succeeds: false);
    final c = await withPin(bio);
    final ctrl = c.read(lockControllerProvider.notifier);
    await ctrl.onLockShown('mở');
    var st = c.read(lockControllerProvider);
    expect(st.phase, LockPhase.locked);
    expect(st.biometricAvailable, isTrue);
    expect(st.busy, isFalse);
    expect(await ctrl.submitPin('4321'), isTrue);
  });

  test('máy không có sinh trắc: không gọi sinh trắc, chỉ dùng mã', () async {
    final bio = FakeBiometrics(available: false);
    final c = await withPin(bio);
    await c.read(lockControllerProvider.notifier).onLockShown('mở');
    expect(bio.calls, 0);
    expect(c.read(lockControllerProvider).biometricAvailable, isFalse);
  });

  test('vào nền khoá lại ngay, không có thời gian ân hạn', () async {
    final c = await withPin(FakeBiometrics());
    final ctrl = c.read(lockControllerProvider.notifier);
    await ctrl.submitPin('4321');
    expect(c.read(lockControllerProvider).phase, LockPhase.unlocked);
    ctrl.lockNow();
    expect(c.read(lockControllerProvider).phase, LockPhase.locked);
  });

  test('đang đặt mã thì lockNow không bỏ qua bước đặt mã', () {
    final c = make(hasPin: false, bio: FakeBiometrics());
    c.read(lockControllerProvider.notifier).lockNow();
    expect(c.read(lockControllerProvider).phase, LockPhase.setup);
  });
}
