import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/prefs.dart';
import 'package:tuiam/core/theme.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/features/settings/notif_setup_screen.dart';
import 'package:tuiam/l10n/app_localizations.dart';
import 'package:tuiam/providers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('5 bước; nhập app + bật công tắc thì lưu; tắt thì rút đồng ý', (t) async {
    t.view.physicalSize = const Size(900, 2400);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    await t.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), initialPrefsProvider.overrideWithValue(const Prefs())],
      child: MaterialApp(
        locale: const Locale('vi'),
        theme: buildTheme(Brightness.light),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          AppL10n.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const NotifSetupScreen(),
      ),
    ));
    await t.pumpAndSettle();
    for (final k in ['1. Giải thích', '2. Đồng ý', '3. Chọn app', '4. Cấp quyền', '5. Kiểm tra']) {
      expect(find.textContaining(k), findsOneWidget);
    }
    expect(Prefs.fromMap(await db.allSettings()).notifEnabled, false);
    await t.enterText(find.byType(TextField), 'com.vcb.app, com.mbmobile');
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    var p = Prefs.fromMap(await db.allSettings());
    expect(p.notifEnabled, true);
    expect(p.notifPackages, {'com.vcb.app', 'com.mbmobile'});
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    p = Prefs.fromMap(await db.allSettings());
    expect(p.notifEnabled, false);
  });
}
