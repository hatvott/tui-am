import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/pin.dart';
import 'core/prefs.dart';
import 'core/theme.dart';
import 'core/secure_store.dart';
import 'data/database.dart';
import 'data/db_open.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PlatformSecureStore();
  AppDatabase db;
  try {
    db = await openAppDatabase(store);
  } on DbKeyLostException {
    runApp(const _DbErrorApp());
    return;
  }
  await db.generateDueRecurrings();
  final prefs = Prefs.fromMap(await db.allSettings());
  final hasPin = await PinService(store).hasPin();
  runApp(ProviderScope(
    overrides: [
      secureStoreProvider.overrideWithValue(store),
      databaseProvider.overrideWithValue(db),
      initialPrefsProvider.overrideWithValue(prefs),
      initialHasPinProvider.overrideWithValue(hasPin),
    ],
    child: const TuiAmApp(),
  ));
}

/// Khoá mã hoá đã mất nhưng DB còn: không tự tạo DB mới đè lên.
class _DbErrorApp extends StatelessWidget {
  const _DbErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildTheme(Brightness.light),
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
      home: Builder(builder: (context) {
        final l = AppL10n.of(context);
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l.dbErrorTitle, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 12),
                  Text(l.dbErrorBody, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
