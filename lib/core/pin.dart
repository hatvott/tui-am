/// Mã 4 số dự phòng: băm có muối, đếm lần sai, chặn tạm khi sai nhiều.
/// Mã chỉ khoá giao diện; khoá mã hoá DB độc lập, không dẫn xuất từ mã này.
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'secure_store.dart';

enum PinResult { ok, wrong, blocked }

class PinCheck {
  const PinCheck(this.result, {this.triesLeft = 0, this.blockedFor = Duration.zero});
  final PinResult result;
  final int triesLeft;
  final Duration blockedFor;
}

const _kHash = 'pin_hash';
const _kSalt = 'pin_salt';
const _kFails = 'pin_fails';
const _kBlockedUntil = 'pin_blocked_until';

/// Số lần sai liên tiếp được phép trước khi bị chặn.
const int kPinTries = 5;

class PinService {
  PinService(this._store, {DateTime Function()? now, Random? random})
      : _now = now ?? DateTime.now,
        _random = random ?? Random.secure();

  final SecureStore _store;
  final DateTime Function() _now;
  final Random _random;

  static bool isValidFormat(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

  Future<bool> hasPin() async => (await _store.read(_kHash)) != null;

  Future<void> setPin(String pin) async {
    if (!isValidFormat(pin)) throw ArgumentError('Mã phải đủ 4 chữ số');
    final salt = base64Encode(List<int>.generate(16, (_) => _random.nextInt(256)));
    await _store.write(_kSalt, salt);
    await _store.write(_kHash, _hash(pin, salt));
    await _store.write(_kFails, '0');
    await _store.delete(_kBlockedUntil);
  }

  Future<PinCheck> verify(String pin) async {
    final blocked = await _remainingBlock();
    if (blocked > Duration.zero) {
      return PinCheck(PinResult.blocked, blockedFor: blocked);
    }
    final salt = await _store.read(_kSalt);
    final hash = await _store.read(_kHash);
    if (salt == null || hash == null) {
      return const PinCheck(PinResult.wrong);
    }
    if (_constantTimeEquals(_hash(pin, salt), hash)) {
      await _store.write(_kFails, '0');
      await _store.delete(_kBlockedUntil);
      return const PinCheck(PinResult.ok);
    }
    final fails = (int.tryParse(await _store.read(_kFails) ?? '0') ?? 0) + 1;
    if (fails % kPinTries == 0) {
      // 30 giây, gấp đôi mỗi đợt 5 lần sai tiếp theo, tối đa 15 phút.
      final round = (fails ~/ kPinTries) - 1;
      final secs = min(30 * (1 << min(round, 5)), 900);
      await _store.write(_kFails, '$fails');
      await _store.write(
          _kBlockedUntil, _now().add(Duration(seconds: secs)).millisecondsSinceEpoch.toString());
      return PinCheck(PinResult.blocked, blockedFor: Duration(seconds: secs));
    }
    await _store.write(_kFails, '$fails');
    return PinCheck(PinResult.wrong, triesLeft: kPinTries - (fails % kPinTries));
  }

  Future<Duration> _remainingBlock() async {
    final until = int.tryParse(await _store.read(_kBlockedUntil) ?? '');
    if (until == null) return Duration.zero;
    final left = DateTime.fromMillisecondsSinceEpoch(until).difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  static String _hash(String pin, String salt) {
    var h = sha256.convert(utf8.encode('$salt:$pin')).bytes;
    for (var i = 0; i < 20000; i++) {
      h = sha256.convert([...h, ...utf8.encode(salt)]).bytes;
    }
    return base64Encode(h);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
