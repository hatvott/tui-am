import 'package:drift/drift.dart';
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

Future<void> tapKeys(WidgetTester t, String digits) async {
  for (final d in digits.split('')) {
    await t.tap(find.text(d).first);
    await t.pump();
  }
}

Future<void> settle(WidgetTester t) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pumpAndSettle();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('PA2: Trang chủ còn được chi, sửa khoản, tìm không dấu, tab Sổ', (t) async {
    t.view.physicalSize = const Size(900, 2000);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);

    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1, 9);
    await t.runAsync(() async {
      await db.addTransaction(
        amount: 45000,
        kind: kindExpense,
        categoryId: 'seed_food',
        note: 'Cà phê',
        occurredAt: first,
        now: first,
      );
      await db.addTransaction(
        amount: 1000000,
        kind: kindExpense,
        categoryId: 'seed_kids',
        note: 'Học phí',
        occurredAt: first,
        now: first,
      );
      await db.setBudget(null, 10000000);
      await db.setBudget('seed_kids', 1200000);
    });

    await t.pumpWidget(
      ProviderScope(
        overrides: [
          secureStoreProvider.overrideWithValue(MemorySecureStore()),
          databaseProvider.overrideWithValue(db),
          initialPrefsProvider.overrideWithValue(const Prefs(languageCode: 'vi')),
          initialHasPinProvider.overrideWithValue(false),
          biometricsProvider.overrideWithValue(FakeBiometrics(available: false)),
        ],
        child: const TuiAmApp(),
      ),
    );
    await t.pumpAndSettle();
    await tapKeys(t, '1234');
    await t.pumpAndSettle();
    await tapKeys(t, '1234');
    await settle(t);

    // Trang chủ PA2: còn được chi = 10.000.000 − 1.045.000
    expect(find.text('Còn được chi tháng này'), findsOneWidget);
    expect(find.text('8.955.000đ'), findsOneWidget);
    expect(find.text('Nhóm chi chính'), findsOneWidget);
    // Con cái 1.000.000/1.200.000 = 83% → có trong nhóm chi chính
    expect(find.text('Con cái'), findsWidgets);

    // Thanh dưới đủ 4 mục + nút giữa
    for (final s in ['Trang chủ', 'Giao dịch', 'Thống kê', 'Sổ']) {
      expect(find.bySemanticsLabel(s), findsWidgets);
    }

    // Chạm khoản gần đây để sửa: 45.000 -> 50.000
    await t.tap(find.text('Cà phê').first);
    await t.pumpAndSettle();
    expect(find.text('Sửa khoản'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await t.tap(find.bySemanticsLabel('Xoá số cuối'));
      await t.pump();
    }
    await tapKeys(t, '50');
    await t.tap(find.text('000').first);
    await t.pump();
    expect(find.text('50.000đ'), findsWidgets);
    await t.tap(find.text('Lưu thay đổi'));
    await settle(t);
    final rows = await t.runAsync(
      () => (db.select(db.transactions)..where((x) => x.note.equals('Cà phê'))).get(),
    );
    expect(rows!.single.amount, 50000);

    // Mở nhập mới: nhóm Con cái báo vượt/còn hạn mức
    await t.tap(find.bySemanticsLabel('Thêm khoản'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Con cái').last);
    await t.pump();
    expect(find.textContaining('Con cái còn 200.000đ'), findsOneWidget);
    // Ghi 200.000 vào Con cái: chạm mốc 100% hạn mức -> nhắc nhẹ
    await tapKeys(t, '2');
    await t.tap(find.text('000').first);
    await tapKeys(t, '00');
    await t.pump();
    expect(find.textContaining('Con cái còn 0đ'), findsOneWidget);
    await t.tap(find.text('Lưu khoản chi'));
    await settle(t);
    expect(find.text('Đã lưu · Con cái đã dùng 100% hạn mức tháng'), findsOneWidget);

    // Tìm không dấu ở tab Giao dịch
    await t.tap(find.bySemanticsLabel('Giao dịch').first);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Tìm').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'ca phe');
    await t.pumpAndSettle();
    expect(find.text('Cà phê'), findsWidgets);
    expect(find.text('Học phí'), findsNothing);
    await t.enterText(find.byType(TextField), 'xyz');
    await t.pumpAndSettle();
    expect(find.text('Không tìm thấy khoản nào'), findsOneWidget);
    await t.tap(find.byTooltip('Đóng'));
    await t.pumpAndSettle();

    // Tab Sổ
    await t.tap(find.bySemanticsLabel('Sổ').first);
    await t.pumpAndSettle();
    expect(find.text('Hạn mức'), findsOneWidget);
    expect(find.text('2 nhóm có hạn mức'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 10));
  });
}
