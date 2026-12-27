import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Hướng dẫn 4 bước tạo Tự động hóa trong app Phím tắt (YC-12b). Chỉ hiện trên iOS.
class IosAutoScreen extends StatelessWidget {
  const IosAutoScreen({super.key});

  static const _channel = MethodChannel('tuiam/shortcuts');

  Future<void> _open() async {
    try {
      await _channel.invokeMethod('openShortcuts');
    } catch (_) {
      // Chưa có cầu nối native: người dùng tự mở app Phím tắt.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final steps = [l.iosAutoStep1, l.iosAutoStep2, l.iosAutoStep3, l.iosAutoStep4];
    return Scaffold(
      appBar: AppBar(title: Text(l.iosAutoTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.iosAutoIntro),
            const SizedBox(height: 16),
            for (var i = 0; i < steps.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(steps[i]),
              ),
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline, size: 16, color: context.colors.mute),
              const SizedBox(width: 6),
              Expanded(child: Text(l.iosAutoNote, style: Theme.of(context).textTheme.bodySmall)),
            ]),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _open, child: Text(l.iosAutoOpen)),
          ],
        ),
      ),
    );
  }
}
