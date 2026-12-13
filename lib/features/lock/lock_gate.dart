import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'lock_controller.dart';
import 'lock_screen.dart';

/// Bọc cả app: hiện màn khoá/đặt mã khi chưa mở, khoá lại mỗi lần vào nền,
/// và che nội dung khi app ở bộ chuyển ứng dụng (ảnh chụp của hệ điều hành).
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> with WidgetsBindingObserver {
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctrl = ref.read(lockControllerProvider.notifier);
    switch (state) {
      case AppLifecycleState.inactive:
        // iOS: hộp Face ID cũng gây inactive; chỉ che hình, chưa khoá.
        if (!_covered) setState(() => _covered = true);
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        // Web (chỉ dùng khi phát triển) không khoá theo tab để dễ thử.
        if (!kIsWeb) ctrl.lockNow();
      case AppLifecycleState.resumed:
        if (_covered) setState(() => _covered = false);
        if (ref.read(lockControllerProvider).phase == LockPhase.locked) {
          ctrl.onLockShown(AppL10n.of(context).lockBiometricReason);
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final phase = ref.watch(lockControllerProvider.select((s) => s.phase));
    final unlocked = phase == LockPhase.unlocked;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Khi chưa mở, không dựng nội dung thật (không để dữ liệu trong cây widget).
        if (unlocked) widget.child else const LockScreen(),
        if (_covered && unlocked)
          Positioned.fill(
            child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
          ),
      ],
    );
  }
}
