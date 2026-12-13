import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/store.dart';
import 'package:tuiam/core/theme.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/features/export/export_screen.dart';
import 'package:tuiam/l10n/app_localizations.dart';
import 'package:tuiam/providers.dart';

class FakeStore implements Store {
  final bought = <String>[];
  @override
  Stream<StoreEvent> get events => const Stream.empty();
  @override
  Future<Map<String, StoreProduct>> products() async => {
        premiumProductId: const StoreProduct(premiumProductId, '199.000 ₫'),
        for (final id in donateProductIds) id: StoreProduct(id, id),
      };
  @override
  Future<bool> buy(String id) async {
    bought.add(id);
    return true;
  }

  @override
  Future<void> restore() async {}
  @override
  void dispose() {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('kỳ xuất: tháng trước qua năm, năm nay', () {
    final p = periodOf(ExportRange.lastMonth, DateTime(2027, 1, 5));
    expect(p.from, DateTime(2026, 12));
    expect(p.to, DateTime(2027, 1));
    expect(periodOf(ExportRange.thisYear, DateTime(2026, 12, 14)).label, '01/01/2026 – 31/12/2026');
  });

  testWidgets('chưa có Premium: xem tóm tắt, bấm xuất mở màn Premium, mua đúng mã sản phẩm', (t) async {
    t.view.physicalSize = const Size(900, 2000);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    final now = DateTime.now();
    await t.runAsync(() async {
      await db.addTransaction(
          amount: 45000, kind: kindExpense, categoryId: 'seed_food', note: 'Cà phê', occurredAt: now, now: now);
      await db.addTransaction(
          amount: 2000000, kind: kindIncome, categoryId: 'seed_otherIn', note: '', occurredAt: now, now: now);
    });
    final store = FakeStore();
    await t.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), storeProvider.overrideWithValue(store)],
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
        home: const ExportScreen(),
      ),
    ));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();

    expect(find.text('2 khoản · Thu 2.000.000đ · Chi 45.000đ'), findsOneWidget);
    expect(find.text('Tính năng Premium'), findsOneWidget);

    await t.tap(find.text('Năm trước'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.text('Kỳ này chưa có khoản nào'), findsOneWidget);
    await t.tap(find.text('Tháng này'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();

    await t.tap(find.text('Xuất PDF'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(find.text('Túi Ấm Premium'), findsOneWidget);
    await t.tap(find.text('Mua 199.000 ₫'));
    await t.pump();
    expect(store.bought, [premiumProductId]);

    // Cửa hàng xác nhận -> cờ premium trên máy -> màn hiện đã có
    await t.runAsync(() => db.setSetting(premiumKey, '1'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(find.text('Bạn đã có Premium. Cảm ơn bạn!'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Tính năng Premium'), findsNothing);

    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 10));
  });
}
