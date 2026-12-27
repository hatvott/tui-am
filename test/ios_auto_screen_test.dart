import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/theme.dart';
import 'package:tuiam/features/pending/ios_auto_screen.dart';
import 'package:tuiam/l10n/app_localizations.dart';

Widget _app(String lang) => MaterialApp(
      locale: Locale(lang),
      theme: buildTheme(Brightness.light),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const IosAutoScreen(),
    );

void main() {
  testWidgets('hướng dẫn 4 bước, vi và en', (t) async {
    t.view.physicalSize = const Size(900, 2400);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app('vi'));
    await t.pumpAndSettle();
    expect(find.text('Tự ghi khi nhận tin (iPhone)'), findsOneWidget);
    for (final n in ['1', '2', '3', '4']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.textContaining('Chạy ngay'), findsOneWidget);
    await t.pumpWidget(_app('en'));
    await t.pumpAndSettle();
    expect(find.textContaining('Run Immediately'), findsOneWidget);
  });
}
