import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/pin.dart';
import 'package:tuiam/core/secure_store.dart';

void main() {
  late MemorySecureStore store;
  late DateTime now;
  late PinService pin;

  setUp(() {
    store = MemorySecureStore();
    now = DateTime(2026, 12, 14, 9);
    pin = PinService(store, now: () => now, random: Random(1));
  });

  test('chưa đặt mã', () async {
    expect(await pin.hasPin(), isFalse);
  });

  test('mã chỉ nhận đúng 4 chữ số', () async {
    expect(PinService.isValidFormat('1234'), isTrue);
    expect(PinService.isValidFormat('123'), isFalse);
    expect(PinService.isValidFormat('12345'), isFalse);
    expect(PinService.isValidFormat('12a4'), isFalse);
    expect(() => pin.setPin('12'), throwsArgumentError);
  });

  test('đặt mã rồi nhập đúng/sai', () async {
    await pin.setPin('2468');
    expect(await pin.hasPin(), isTrue);
    expect((await pin.verify('2468')).result, PinResult.ok);
    final w = await pin.verify('0000');
    expect(w.result, PinResult.wrong);
    expect(w.triesLeft, kPinTries - 1);
  });

  test('không lưu mã dạng rõ trong kho', () async {
    await pin.setPin('2468');
    expect(store.data.values.any((v) => v.contains('2468')), isFalse);
  });

  test('sai 5 lần bị chặn 30 giây, hết hạn thì thử lại được', () async {
    await pin.setPin('2468');
    for (var i = 0; i < kPinTries - 1; i++) {
      expect((await pin.verify('0000')).result, PinResult.wrong);
    }
    final b = await pin.verify('0000');
    expect(b.result, PinResult.blocked);
    expect(b.blockedFor, const Duration(seconds: 30));
    // đang bị chặn: nhập đúng cũng không mở
    expect((await pin.verify('2468')).result, PinResult.blocked);
    now = now.add(const Duration(seconds: 31));
    expect((await pin.verify('2468')).result, PinResult.ok);
  });

  test('nhập đúng thì đếm lại từ đầu; đợt chặn sau dài gấp đôi', () async {
    await pin.setPin('2468');
    for (var i = 0; i < kPinTries; i++) {
      await pin.verify('0000');
    }
    now = now.add(const Duration(seconds: 31));
    // đợt 2 (lần sai thứ 6..10) chưa reset vì chưa nhập đúng
    for (var i = 0; i < kPinTries - 1; i++) {
      await pin.verify('0000');
    }
    final b = await pin.verify('0000');
    expect(b.blockedFor, const Duration(seconds: 60));
  });

  test('trạng thái chặn còn sau khi khởi động lại (cùng kho)', () async {
    await pin.setPin('2468');
    for (var i = 0; i < kPinTries; i++) {
      await pin.verify('0000');
    }
    final again = PinService(store, now: () => now);
    expect((await again.verify('2468')).result, PinResult.blocked);
  });
}
