import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/biometrics.dart';
import '../../core/pin.dart';
import '../../providers.dart';

enum LockPhase { setup, locked, unlocked }

class LockState {
  const LockState({
    required this.phase,
    this.biometricAvailable = false,
    this.busy = false,
    this.triesLeft,
    this.blockedFor,
    this.mismatch = false,
  });

  final LockPhase phase;
  final bool biometricAvailable;
  final bool busy; // đang hiện hộp sinh trắc
  final int? triesLeft; // sau khi nhập sai
  final Duration? blockedFor;
  final bool mismatch; // đặt mã: hai lần không khớp

  LockState copyWith({
    LockPhase? phase,
    bool? biometricAvailable,
    bool? busy,
    int? triesLeft,
    Duration? blockedFor,
    bool? mismatch,
    bool clearErrors = false,
  }) =>
      LockState(
        phase: phase ?? this.phase,
        biometricAvailable: biometricAvailable ?? this.biometricAvailable,
        busy: busy ?? this.busy,
        triesLeft: clearErrors ? null : (triesLeft ?? this.triesLeft),
        blockedFor: clearErrors ? null : (blockedFor ?? this.blockedFor),
        mismatch: clearErrors ? false : (mismatch ?? this.mismatch),
      );
}

/// Quy tắc khoá (yêu cầu 14/12/2026):
/// - Mỗi lần mở app và mỗi lần quay lại từ nền đều khoá, không có thời gian ân hạn.
/// - Có sinh trắc thì hỏi sinh trắc trước; mã 4 số luôn có để dự phòng.
/// - Máy không có sinh trắc: bắt buộc đặt mã (lần đầu mở app).
class LockController extends Notifier<LockState> {
  String? _firstPin;

  PinService get _pin => ref.read(pinServiceProvider);
  Biometrics get _bio => ref.read(biometricsProvider);

  @override
  LockState build() {
    final hasPin = ref.read(initialHasPinProvider);
    return LockState(phase: hasPin ? LockPhase.locked : LockPhase.setup);
  }

  /// Gọi khi màn khoá hiện: cập nhật tình trạng sinh trắc rồi tự hỏi sinh trắc.
  Future<void> onLockShown(String reason) async {
    if (state.phase != LockPhase.locked) return;
    final available = await _bio.isAvailable();
    state = state.copyWith(biometricAvailable: available);
    if (available) await tryBiometric(reason);
  }

  Future<void> tryBiometric(String reason) async {
    if (state.phase != LockPhase.locked || state.busy) return;
    state = state.copyWith(busy: true);
    final ok = await _bio.authenticate(reason);
    if (ok && state.phase == LockPhase.locked) {
      state = state.copyWith(phase: LockPhase.unlocked, busy: false, clearErrors: true);
    } else {
      state = state.copyWith(busy: false);
    }
  }

  /// Nhập đủ 4 số ở màn khoá. Trả true nếu mở được.
  Future<bool> submitPin(String pin) async {
    if (state.phase != LockPhase.locked) return false;
    final r = await _pin.verify(pin);
    switch (r.result) {
      case PinResult.ok:
        state = state.copyWith(phase: LockPhase.unlocked, clearErrors: true);
        return true;
      case PinResult.wrong:
        state = state.copyWith(triesLeft: r.triesLeft, blockedFor: Duration.zero);
        return false;
      case PinResult.blocked:
        state = state.copyWith(blockedFor: r.blockedFor);
        return false;
    }
  }

  /// Đặt mã lần đầu: gọi 2 lần (nhập, rồi nhập lại). Trả true khi đã lưu xong.
  Future<bool> submitSetupPin(String pin) async {
    if (state.phase != LockPhase.setup) return false;
    if (_firstPin == null) {
      _firstPin = pin;
      state = state.copyWith(mismatch: false);
      return false;
    }
    if (_firstPin != pin) {
      _firstPin = null;
      state = state.copyWith(mismatch: true);
      return false;
    }
    await _pin.setPin(pin);
    _firstPin = null;
    state = state.copyWith(phase: LockPhase.unlocked, clearErrors: true);
    return true;
  }

  void setBlockLeft(Duration left) => state = state.copyWith(blockedFor: left);

  void clearBlock() => state = state.copyWith(clearErrors: true);

  bool get isConfirmingSetup => _firstPin != null;

  /// Vào nền: khoá ngay. Không khoá khi đang hiện hộp sinh trắc.
  void lockNow() {
    if (state.phase == LockPhase.unlocked) {
      state = state.copyWith(phase: LockPhase.locked, clearErrors: true);
    }
  }
}

final lockControllerProvider =
    NotifierProvider<LockController, LockState>(LockController.new);
