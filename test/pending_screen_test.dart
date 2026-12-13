import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/theme.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/features/pending/pending_screen.dart';
import 'package:tuiam/l10n/app_localizations.dart';
import 'package:tuiam/providers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('dán tin -> thấy khoản chờ -> Ghi thành giao dịch', (t) async {
    t.view.physicalSize = const Size(900, 2000);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);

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
        home: const PendingScreen(),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.textContaining('Chưa có khoản nào chờ'), findsOneWidget);

    // Tin GIẢ LẬP
    await t.enterText(find.byType(TextField),
        'VCB: TK 0011001234567 -650,000 VND luc 12/12/2026 08:10. SD 1,350,000 VND. ND: di cho sang');
    await t.tap(find.text('Đọc tin'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.text('di cho sang'), findsOneWidget);
    expect(find.text('−650.000đ'), findsOneWidget);
    expect(find.text('Đi chợ'), findsOneWidget);

    await t.tap(find.text('Ghi').last);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    final tx = await t.runAsync(() => db.select(db.transactions).get());
    expect(tx!.single.amount, 650000);
    expect(tx.single.categoryId, 'seed_market');
    expect(find.text('di cho sang'), findsNothing);

    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 10));
  });
}
