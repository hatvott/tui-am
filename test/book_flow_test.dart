import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/theme.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/features/book/book_screen.dart';
import 'package:tuiam/l10n/app_localizations.dart';
import 'package:tuiam/providers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Sổ: tài sản ròng, hiếu hỷ nhắc lần trước họ mừng', (t) async {
    t.view.physicalSize = const Size(900, 2400);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    final today = DateTime.now();
    await t.runAsync(() async {
      await db.addAsset(type: assetGold, name: 'Nhẫn', quantity: 2, unit: 'chi', unitPrice: 8350000, cost: 15000000);
      await db.addDeposit(bank: 'VCB', principal: 100000000, ratePercent: 5.5, termMonths: 6, startDate: today);
      await db.addLoan(person: 'Tuấn', lent: true, amount: 5000000, date: today);
      await db.addGift(person: 'Lan', event: 'wedding', given: false, amount: 500000, date: DateTime(2025, 5, 1));
      await db.addGoal(name: 'Xe máy cho con', target: 35000000, saved: 14000000);
    });

    await t.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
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
        home: const Scaffold(body: BookScreen()),
      ),
    ));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();

    // 2 chỉ × 8.350.000 + 100.000.000 (lãi dồn 0 ngày) + cho vay 5.000.000
    expect(find.text('121.700.000đ'), findsOneWidget);
    expect(find.text('Xe máy cho con'), findsOneWidget);
    expect(find.text('Phải thu 5 tr'), findsOneWidget);

    await t.tap(find.text('Hiếu hỷ'));
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm khoản hiếu hỷ'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Người'), 'lan');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.text('Lần trước Lan mừng mình 500.000đ (01/05/2025)'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 10));
  });
}
