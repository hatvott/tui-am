import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Sinh trắc (Face ID / vân tay). Chỉ khoá giao diện, không liên quan khoá DB.
abstract class Biometrics {
  /// Máy có sinh trắc đã đăng ký dùng được không.
  Future<bool> isAvailable();

  /// Hiện hộp xác thực của hệ điều hành; true nếu thành công, false nếu huỷ/thất bại.
  Future<bool> authenticate(String reason);
}

class PlatformBiometrics implements Biometrics {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false; // web chỉ để xem thử khi phát triển
    try {
      if (!await _auth.isDeviceSupported()) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty;
    } on PlatformException {
      return false;
    } on UnimplementedError {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // biometricOnly: dùng sinh trắc thật; mã dự phòng là mã 4 số của app, không phải mã máy.
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

class FakeBiometrics implements Biometrics {
  FakeBiometrics({this.available = false, this.succeeds = true});
  bool available;
  bool succeeds;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    calls++;
    return succeeds;
  }
}
