import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'lock_controller.dart';

/// Màn khoá và màn đặt mã lần đầu dùng chung một bố cục.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String _pin = '';
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onShown());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _onShown() {
    if (!mounted) return;
    final l = AppL10n.of(context);
    ref
        .read(lockControllerProvider.notifier)
        .onLockShown(l.lockBiometricReason);
  }

  Future<void> _press(String d) async {
    final st = ref.read(lockControllerProvider);
    if (st.blockedFor != null && st.blockedFor! > Duration.zero) return;
    if (_pin.length >= 4) return;
    setState(() => _pin += d);
    if (_pin.length < 4) return;
    final entered = _pin;
    final ctrl = ref.read(lockControllerProvider.notifier);
    if (st.phase == LockPhase.setup) {
      await ctrl.submitSetupPin(entered);
      if (mounted) setState(() => _pin = '');
    } else {
      final ok = await ctrl.submitPin(entered);
      if (!ok && mounted) {
        setState(() => _pin = '');
        _startCountdown();
      }
    }
  }

  void _startCountdown() {
    _tick?.cancel();
    final b = ref.read(lockControllerProvider).blockedFor;
    if (b == null || b <= Duration.zero) return;
    var left = b;
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      left -= const Duration(seconds: 1);
      if (left <= Duration.zero) {
        t.cancel();
        ref.read(lockControllerProvider.notifier).clearBlock();
      } else {
        ref.read(lockControllerProvider.notifier).setBlockLeft(left);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final st = ref.watch(lockControllerProvider);
    final ctrl = ref.read(lockControllerProvider.notifier);
    final c = context.colors;
    final setup = st.phase == LockPhase.setup;
    final confirming = setup && ctrl.isConfirmingSetup;

    final title = !setup
        ? l.lockTitle
        : (confirming ? l.setupConfirmTitle : l.setupTitle);
    final sub = !setup ? l.lockSubtitle : l.setupSubtitle;

    String? error;
    if (st.mismatch && setup && !confirming) error = l.setupMismatch;
    if (st.blockedFor != null && st.blockedFor! > Duration.zero) {
      error = l.lockBlocked(st.blockedFor!.inSeconds);
    } else if (!setup && st.triesLeft != null) {
      error = l.lockWrong(st.triesLeft!);
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 40, color: c.mute),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sub,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    label: '${_pin.length}/4',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _pin.length
                                  ? Theme.of(context).colorScheme.onSurface
                                  : null,
                              border: Border.all(color: c.edge, width: 2),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(
                      child: error == null
                          ? null
                          : Text(
                              error,
                              textAlign: TextAlign.center,
                              semanticsLabel: error,
                            ),
                    ),
                  ),
                  _Keypad(
                    onDigit: _press,
                    onBackspace: () => setState(
                      () => _pin = _pin.isEmpty
                          ? _pin
                          : _pin.substring(0, _pin.length - 1),
                    ),
                    onBiometric: !setup && st.biometricAvailable
                        ? () => ctrl.tryBiometric(l.lockBiometricReason)
                        : null,
                    biometricLabel: l.lockUseBiometric,
                    backspaceLabel: l.backspace,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
    required this.onBiometric,
    required this.biometricLabel,
    required this.backspaceLabel,
  });

  final void Function(String) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometric;
  final String biometricLabel;
  final String backspaceLabel;

  @override
  Widget build(BuildContext context) {
    Widget key(String d) => _Key(label: d, onTap: () => onDigit(d));
    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(children: [for (final d in row) Expanded(child: key(d))]),
        Row(
          children: [
            Expanded(
              child: onBiometric == null
                  ? const SizedBox(height: 64)
                  : _Key(
                      icon: Icons.fingerprint,
                      semantic: biometricLabel,
                      onTap: onBiometric!,
                    ),
            ),
            Expanded(child: key('0')),
            Expanded(
              child: _Key(
                icon: Icons.backspace_outlined,
                semantic: backspaceLabel,
                onTap: onBackspace,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({this.label, this.icon, this.semantic, required this.onTap});
  final String? label;
  final IconData? icon;
  final String? semantic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Semantics(
        button: true,
        label: semantic ?? label,
        excludeSemantics: true,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: SizedBox(
              height: 64,
              child: Center(
                child: label != null
                    ? Text(
                        label!,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : Icon(icon, size: 28),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
