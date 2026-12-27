import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'features/home/home_shell.dart';
import 'features/lock/lock_gate.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

class TuiAmApp extends ConsumerWidget {
  const TuiAmApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider);
    return MaterialApp(
      onGenerateTitle: (c) => AppL10n.of(c).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: prefs.themeMode,
      locale: prefs.locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Ngôn ngữ máy không phải vi/en thì dùng tiếng Việt.
      localeResolutionCallback: (device, supported) {
        for (final s in supported) {
          if (s.languageCode == device?.languageCode) return s;
        }
        return const Locale('vi');
      },
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        // Cỡ chữ app nhân với cỡ chữ hệ thống.
        final system = mq.textScaler.scale(100) / 100;
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear((system * prefs.textScale).clamp(1.0, 2.0))),
          child: LockGate(child: child!),
        );
      },
      home: const HomeShell(),
    );
  }
}
