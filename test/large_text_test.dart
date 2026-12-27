import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/app.dart';
import 'package:tuiam/core/biometrics.dart';
import 'package:tuiam/core/prefs.dart';
import 'package:tuiam/core/secure_store.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/providers.dart';

/// Chữ lớn nhất (app 1,3 x hệ thống 2,0, bị chặn ở 2,0) trên máy 360x640: không tràn ở các tab chính.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Chữ lớn 1,3 x 2,0: các tab và Nhập nhanh không tràn', (t) async {
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2.0;
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);

    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          secureStoreProvider.overrideWithValue(MemorySecureStore()),
          databaseProvider.overrideWithValue(db),
          initialPrefsProvider.overrideWithValue(
            const Prefs(languageCode: 'vi', textScale: 1.3),
          ),
          initialHasPinProvider.overrideWithValue(false),
          biometricsProvider.overrideWithValue(
            FakeBiometrics(available: false),
          ),
        ],
        child: const TuiAmApp(),
      ),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      for (final d in '1234'.split('')) {
        await t.ensureVisible(find.text(d).first);
        await t.pump();
        await t.tap(find.text(d).first);
        await t.pump();
      }
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await t.pumpAndSettle();
    }
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull, reason: 'Trang chủ');
    for (final s in ['Giao dịch', 'Thống kê', 'Sổ']) {
      await t.tap(find.text(s).last);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: s);
    }
    await t.tap(find.byIcon(Icons.add).last);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull, reason: 'Nhập nhanh');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
