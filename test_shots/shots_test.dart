// Chụp ảnh màn hình app thật (không chạy trong bộ test thường).
// Chạy: flutter test test_shots/shots_test.dart --update-goldens
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/app.dart';
import 'package:tuiam/core/biometrics.dart';
import 'package:tuiam/core/prefs.dart';
import 'package:tuiam/core/secure_store.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/providers.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

Future<void> tapKeys(WidgetTester t, String digits) async {
  for (final d in digits.split('')) {
    await t.tap(find.text(d).first);
    await t.pump();
  }
}

Future<void> shot(WidgetTester t, String name) async {
  await t.pumpAndSettle();
  await expectLater(find.byType(TuiAmApp), matchesGoldenFile('goldens/$name.png'));
}

Future<void> run(WidgetTester t, {required ThemeMode mode, required String suffix, double textScale = 1.0}) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
  final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
  addTearDown(db.close);
  final now = DateTime.now();
  DateTime d(int day, [int h = 9]) => DateTime(now.year, now.month, day.clamp(1, now.day), h);
  await t.runAsync(() async {
    await db.addTransaction(amount: 18000000, kind: kindIncome, categoryId: 'seed_salary', note: 'Lương anh', occurredAt: d(1), now: now);
    await db.addTransaction(amount: 12000000, kind: kindIncome, categoryId: 'seed_salary', note: 'Lương em', occurredAt: d(1, 10), now: now);
    await db.addTransaction(amount: 1850000, kind: kindExpense, categoryId: 'seed_bills', note: 'Tiền điện', occurredAt: d(5), now: now);
    await db.addTransaction(amount: 3200000, kind: kindExpense, categoryId: 'seed_kids', note: 'Học phí bé', occurredAt: d(6), now: now);
    await db.addTransaction(amount: 650000, kind: kindExpense, categoryId: 'seed_market', note: 'Đi chợ', occurredAt: d(10), now: now);
    await db.addTransaction(amount: 45000, kind: kindExpense, categoryId: 'seed_food', note: 'Cà phê', occurredAt: d(12), now: now);
    await db.addTransaction(amount: 500000, kind: kindExpense, categoryId: 'seed_gift', note: 'Mừng cưới Lan', occurredAt: d(13), now: now);
    await db.addTransaction(amount: 2000000, kind: kindIncome, categoryId: 'seed_bonus', note: 'Thưởng', occurredAt: d(13, 11), now: now);
    await db.addRecurring(amount: 1850000, kind: kindExpense, categoryId: 'seed_bills', dayOfMonth: 5, note: 'Tiền điện', now: now);
    await db.addRecurring(amount: 4000000, kind: kindExpense, categoryId: 'seed_home', dayOfMonth: (now.day + 3).clamp(1, 28), note: 'Tiền nhà', now: now);
    final pm = DateTime(now.year, now.month - 1, 10);
    await db.addTransaction(amount: 5200000, kind: kindExpense, categoryId: 'seed_market', note: 'Đi chợ', occurredAt: pm, now: pm);
    await db.addTransaction(amount: 30000000, kind: kindIncome, categoryId: 'seed_salary', note: 'Lương', occurredAt: pm, now: pm);
    await db.addTransaction(amount: 45000, kind: kindExpense, categoryId: 'seed_food', note: 'Cà phê', occurredAt: d(11), now: now);
    await db.setBudget(null, 15000000);
    await db.setBudget('seed_kids', 4000000);
    await db.setBudget('seed_bills', 2000000);
    await db.setBudget('seed_food', 5000000);
    // Sổ (số minh hoạ)
    await db.addAsset(type: assetGold, name: 'Vàng cưới 9999', quantity: 10, unit: 'chi', unitPrice: 8350000, cost: 52000000);
    await db.addAsset(type: assetLand, name: 'Đất quê nội', quantity: 1, unit: '', unitPrice: 720000000, cost: 450000000);
    await db.addDeposit(bank: 'Vietcombank', principal: 100000000, ratePercent: 5.2, termMonths: 6, startDate: DateTime(now.year, now.month - 5, 20));
    await db.addLoan(person: 'Chú Tư', lent: true, amount: 5000000, date: DateTime(now.year, now.month - 2, 1), dueDate: DateTime(now.year, now.month + 1, 1));
    await db.addGift(person: 'Lan', event: 'wedding', given: false, amount: 500000, date: DateTime(now.year - 1, 5, 1));
    await db.addGift(person: 'Anh Hùng', event: 'housewarming', given: true, amount: 300000, date: DateTime(now.year, now.month - 1, 8));
    await db.addGoal(name: 'Quỹ khẩn cấp', target: 90000000, saved: 48000000, emergency: true);
    await db.addGoal(name: 'Xe máy cho con', target: 35000000, saved: 14000000);
    await db.addPendingsFromText('VCB: TK 0011001234567 -250,000 VND luc ${now.day}/${now.month}/${now.year} 07:30. SD 9,750,000 VND. ND: grabfood com trua', now: now);
  });
  await t.pumpWidget(ProviderScope(
    overrides: [
      secureStoreProvider.overrideWithValue(MemorySecureStore()),
      databaseProvider.overrideWithValue(db),
      initialPrefsProvider.overrideWithValue(Prefs(languageCode: 'vi', themeMode: mode, textScale: textScale)),
      initialHasPinProvider.overrideWithValue(false),
      biometricsProvider.overrideWithValue(FakeBiometrics(available: false)),
    ],
    child: const TuiAmApp(),
  ));
  await t.pumpAndSettle();
  await shot(t, '00_dat_ma$suffix');
  await tapKeys(t, '1234');
  await t.pumpAndSettle();
  await tapKeys(t, '1234');
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await shot(t, '01_trang_chu$suffix');
  await t.tap(find.bySemanticsLabel('Thêm khoản'));
  await shot(t, '02_nhap_chi_rong$suffix');
  await t.tap(find.bySemanticsLabel('Ăn uống').last);
  await tapKeys(t, '45');
  await t.tap(find.text('000').first);
  await shot(t, '02_nhap_chi$suffix');
  await t.tap(find.textContaining('Thu').first);
  await shot(t, '02_nhap_thu$suffix');
  await t.tap(find.byTooltip('Đóng'));
  await t.pumpAndSettle();
  await t.tap(find.bySemanticsLabel('Giao dịch').first);
  await shot(t, '03_giao_dich$suffix');
  await t.dragUntilVisible(find.text('Học phí bé'), find.byType(ListView).hitTestable().last, const Offset(0, -200));
  await t.pumpAndSettle();
  await t.tap(find.text('Học phí bé').first);
  await shot(t, '03b_sua_khoan$suffix');
  await t.tap(find.byTooltip('Đóng'));
  await t.pumpAndSettle();
  await t.tap(find.byTooltip('Tìm').last);
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField), 'ca phe');
  await shot(t, '03c_tim$suffix');
  await t.tap(find.byTooltip('Đóng'));
  await t.pumpAndSettle();
  await t.tap(find.bySemanticsLabel('Thống kê').first);
  await shot(t, '04_thong_ke$suffix');
  await t.tap(find.bySemanticsLabel('Sổ').first);
  await shot(t, '06_so$suffix');
  if (textScale != 1.0) {
    // Chữ lớn: chỉ cần các màn chính.
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 10));
    return;
  }
  await t.tap(find.text('Vàng, đất').last);
  await shot(t, '09_vang_dat$suffix');
  await t.tap(find.byType(BackButton));
  await t.pumpAndSettle();
  await t.tap(find.text('Hiếu hỷ').last);
  await t.pumpAndSettle();
  await t.tap(find.text('Thêm khoản hiếu hỷ'));
  await t.pumpAndSettle();
  await t.enterText(find.widgetWithText(TextField, 'Người'), 'Lan');
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await shot(t, '10_hieu_hy$suffix');
  await t.tap(find.text('Huỷ'));
  await t.pumpAndSettle();
  await t.tap(find.byType(BackButton));
  await t.pumpAndSettle();
  await t.scrollUntilVisible(find.text('Chờ xác nhận').last, 200);
  await t.dragUntilVisible(find.text('Danh mục').last, find.byType(Scrollable).hitTestable().first, const Offset(0, -200));
  await t.pumpAndSettle();
  await t.tap(find.text('Chờ xác nhận').hitTestable().last);
  await shot(t, '11_cho_xac_nhan$suffix');
  await t.tap(find.byType(BackButton));
  await t.pumpAndSettle();
  await t.scrollUntilVisible(find.text('Xuất báo cáo').last, 200);
  await t.tap(find.text('Xuất báo cáo').hitTestable().last);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await shot(t, '12_xuat_bao_cao$suffix');
  await t.tap(find.text('Xuất PDF'));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await shot(t, '13_premium$suffix');
  await t.tap(find.byType(BackButton));
  await t.pumpAndSettle();
  await t.tap(find.byType(BackButton));
  await t.pumpAndSettle();
  await t.tap(find.bySemanticsLabel('Trang chủ').first);
  await t.pumpAndSettle();
  await t.tap(find.byTooltip('Cài đặt'));
  await shot(t, '05_cai_dat$suffix');
  await t.scrollUntilVisible(find.text('Dữ liệu của bạn · Giới thiệu'), 200);
  await t.tap(find.text('Sao lưu, khôi phục'));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await shot(t, '14_sao_luu$suffix');
  await t.tap(find.byType(BackButton));
  await t.pumpAndSettle();
  await t.tap(find.text('Dữ liệu của bạn · Giới thiệu'));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await shot(t, '15_du_lieu$suffix');
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await t.pump(const Duration(milliseconds: 10));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() async {
    await _font('Roboto', ['C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/segoeuib.ttf']);
    await _font('FlutterTest', ['C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/segoeuib.ttf']);
    await _font('MaterialIcons', ['C:/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf']);
  });
  testWidgets('sáng', (t) => run(t, mode: ThemeMode.light, suffix: ''));
  testWidgets('tối', (t) => run(t, mode: ThemeMode.dark, suffix: '_toi'));
  testWidgets('chữ lớn', (t) => run(t, mode: ThemeMode.light, suffix: '_lon', textScale: 1.3));
}
