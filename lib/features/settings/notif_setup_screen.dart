import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Bật đọc thông báo ngân hàng Android qua 5 bước (YC-11). Mặc định tắt; công tắc là rút đồng ý.
class NotifSetupScreen extends ConsumerStatefulWidget {
  const NotifSetupScreen({super.key});

  @override
  ConsumerState<NotifSetupScreen> createState() => _NotifSetupScreenState();
}

class _NotifSetupScreenState extends ConsumerState<NotifSetupScreen> {
  static const _channel = MethodChannel('tuiam/notif');
  late final _pkgs = TextEditingController(text: ref.read(prefsProvider).notifPackages.join(', '));

  @override
  void dispose() {
    _pkgs.dispose();
    super.dispose();
  }

  Set<String> _parse() => _pkgs.text.split(RegExp(r'[,\s]+')).where((e) => e.isNotEmpty).toSet();

  Future<void> _grant() async {
    try {
      await _channel.invokeMethod('openAccessSettings');
    } catch (_) {
      // Chưa có cầu nối Kotlin: người dùng tự vào Cài đặt.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final on = ref.watch(prefsProvider).notifEnabled;
    final n = ref.read(prefsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifTitle)),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(l.notifStep1),
          const SizedBox(height: 12),
          Text(l.notifStep2),
          const SizedBox(height: 12),
          Text(l.notifStep3, style: Theme.of(context).textTheme.titleSmall),
          TextField(
            controller: _pkgs,
            decoration: InputDecoration(hintText: l.notifPkgHint),
            onChanged: (_) => n.setNotifPackages(_parse()),
          ),
          const SizedBox(height: 12),
          Text(l.notifStep4),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(onPressed: _grant, child: Text(l.notifGrant)),
          ),
          const SizedBox(height: 12),
          Text(l.notifStep5),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.notifConsent),
            value: on,
            onChanged: (v) async {
              await n.setNotifPackages(_parse());
              await n.setNotifEnabled(v);
            },
          ),
        ]),
      ),
    );
  }
}
