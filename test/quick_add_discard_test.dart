import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/prefs.dart';
import 'package:tuiam/core/theme.dart';
import 'package:tuiam/core/secure_store.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/features/quick_add/quick_add_screen.dart';
import 'package:tuiam/l10n/app_localizations.dart';
import 'package:tuiam/providers.dart';

/// Rà soát UX T3: đang gõ dở số tiền thì cả nút X lẫn cử chỉ back đều hỏi trước khi bỏ.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> finish(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  }

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(780, 1600);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          secureStoreProvider.overrideWithValue(MemorySecureStore()),
          databaseProvider.overrideWithValue(db),
          initialPrefsProvider.overrideWithValue(const Prefs(languageCode: 'vi')),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: [
            AppL10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppL10n.supportedLocales,
          home: Builder(
            builder: (c) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(c).push(
                  MaterialPageRoute<void>(builder: (_) => const QuickAddScreen()),
                ),
                child: const Text('mo'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.tap(find.text('mo'));
    await t.pump(const Duration(milliseconds: 600));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(QuickAddScreen), findsOneWidget);
  }

  testWidgets('chưa gõ số: back thoát luôn, không hỏi', (t) async {
    await open(t);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Bỏ khoản đang nhập?'), findsNothing);
    expect(find.byType(QuickAddScreen), findsNothing);
    await finish(t);
  });

  testWidgets('đã gõ số: back hệ thống và nút X đều hỏi; giữ lại thì ở lại, bỏ thì thoát', (t) async {
    await open(t);
    await t.tap(find.text('5').last);
    await t.pump();

    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Bỏ khoản đang nhập?'), findsOneWidget);
    await t.tap(find.text("Nhập tiếp"));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(QuickAddScreen), findsOneWidget);

    await t.tap(find.byIcon(Icons.close));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Bỏ khoản đang nhập?'), findsOneWidget);
    await t.tap(find.text("Bỏ"));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(QuickAddScreen), findsNothing);
    await finish(t);
  });
}
