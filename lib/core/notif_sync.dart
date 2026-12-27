import 'package:flutter/services.dart';

import '../data/database.dart';
import 'prefs.dart';

/// Cầu nối với dịch vụ đọc thông báo Android (chỉ có ở bản `full`; bản `core` không có phía native
/// nên mọi lệnh đều bị bỏ qua êm). YC-11.
const _channel = MethodChannel('tuiam/notif');

Future<void> pushNotifConfig(Prefs p) async {
  try {
    await _channel.invokeMethod('setConfig', {'enabled': p.notifEnabled, 'pkgs': p.notifPackages.toList()});
  } catch (_) {}
}

/// Lấy thông báo đang chờ ở phía native, bóc thành nháp. Trả về số nháp mới.
Future<int> drainNotifications(AppDatabase db, Prefs p) async {
  if (!p.notifEnabled) return 0;
  try {
    final items = await _channel.invokeListMethod<Map>('drain') ?? const [];
    var added = 0;
    for (final m in items) {
      added += await db.addPendingFromNotification(
        enabled: p.notifEnabled,
        allowedPackages: p.notifPackages,
        packageName: '${m['pkg']}',
        text: '${m['text']}',
        now: DateTime.fromMillisecondsSinceEpoch((m['at'] as num).toInt()),
      );
    }
    return added;
  } catch (_) {
    return 0;
  }
}
