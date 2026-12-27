import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/prefs.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/providers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('mặc định tắt; bật, chọn app, rút đồng ý được lưu và đọc lại', () async {
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    expect(Prefs.fromMap(await db.allSettings()).notifEnabled, false);
    final c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      initialPrefsProvider.overrideWithValue(const Prefs()),
    ]);
    addTearDown(c.dispose);
    final n = c.read(prefsProvider.notifier);
    await n.setNotifPackages({'com.vcb.app', 'com.mbmobile'});
    await n.setNotifEnabled(true);
    var p = Prefs.fromMap(await db.allSettings());
    expect(p.notifEnabled, true);
    expect(p.notifPackages, {'com.vcb.app', 'com.mbmobile'});
    await n.setNotifEnabled(false);
    p = Prefs.fromMap(await db.allSettings());
    expect(p.notifEnabled, false);
  });
}
