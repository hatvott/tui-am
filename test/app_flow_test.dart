import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/app.dart';
import 'package:tuiam/core/biometrics.dart';
import 'package:tuiam/core/pin.dart';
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

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('đặt mã, mở khoá, nhập 45k, thấy ở Trang chủ và Giao dịch, rồi vào nền thì khoá lại',
      (t) async {
    t.view.physicalSize = const Size(900, 2000);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);

    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    final store = MemorySecureStore();
    addTearDown(() async {
      await db.close();
    });

    await t.pumpWidget(ProviderScope(
      overrides: [
        secureStoreProvider.overrideWithValue(store),
        databaseProvider.overrideWithValue(db),
        initialPrefsProvider.overrideWithValue(const Prefs(languageCode: 'vi')),
        initialHasPinProvider.overrideWithValue(false),
        biometricsProvider.overrideWithValue(FakeBiometrics(available: false)),
      ],
      child: const TuiAmApp(),
    ));
    await t.pumpAndSettle();

    // Màn đặt mã: chưa thấy nội dung app
    expect(find.text('Đặt mã 4 số'), findsOneWidget);
    expect(find.text('Trang chủ'), findsNothing);
    await tapKeys(t, '1234');
    await t.pumpAndSettle();
    expect(find.text('Nhập lại mã'), findsOneWidget);
    await tapKeys(t, '1234');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();

    // Trang chủ rỗng
    expect(find.text('Chưa có khoản nào'), findsWidgets);

    // Mở Nhập nhanh, gõ một câu
    await t.tap(find.bySemanticsLabel('Thêm khoản'));
    await t.pumpAndSettle();
    expect(find.text('Gõ số tiền để lưu'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'cà phê 45k');
    await t.pumpAndSettle();
    expect(find.text('45.000đ'), findsOneWidget);
    await t.tap(find.text('Lưu khoản chi'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();

    // Đã lưu thật vào DB
    final rows = await t.runAsync(() => db.select(db.transactions).get());
    expect(rows, hasLength(1));
    expect(rows!.single.amount, 45000);
    expect(rows.single.note, 'cà phê');
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('cà phê'), findsWidgets);
    expect(find.text('−45.000đ'), findsWidgets);

    // Vào nền thì khoá ngay
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Nhập mã để mở Túi Ấm'), findsOneWidget);
    expect(find.text('cà phê'), findsNothing);

    // Sai mã rồi đúng mã
    await tapKeys(t, '0000');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();
    expect(find.text('Sai mã. Còn 4 lần thử.'), findsOneWidget);
    await tapKeys(t, '1234');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();
    expect(find.text('Nhập mã để mở Túi Ấm'), findsNothing);
    expect(await t.runAsync(() => PinService(store).hasPin()), isTrue);

    // Gỡ cây widget để drift huỷ các timer luồng truy vấn trước khi test kết thúc
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 10));
  });
}
