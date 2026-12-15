import 'dart:io';

import 'dart:async';

import 'package:flutter/material.dart';
import 'core/gold_feed.dart';
import 'features/about/data_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/pin.dart';
import 'core/prefs.dart';
import 'core/theme.dart';
import 'core/secure_store.dart';
import 'core/store.dart';
import 'data/database.dart';
import 'data/backup.dart';
import 'data/db_open.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicense();
  final store = PlatformSecureStore();
  OpenedDb opened;
  try {
    opened = await openAppDatabaseFull(store);
  } on DbKeyLostException {
    runApp(const _DbErrorApp());
    return;
  }
  runApp(_AppRoot(store: store, opened: opened, start: await _prepare(store, opened.db)));
}

Future<(Prefs, bool)> _prepare(SecureStore store, AppDatabase db) async {
  await db.generateDueRecurrings();
  unawaited(autoUpdateGold(db)); // chỉ chạy khi người dùng đã bật công tắc
  final prefs = Prefs.fromMap(await db.allSettings());
  final hasPin = await PinService(store).hasPin();
  return (prefs, hasPin);
}

/// Giữ DB và dựng lại toàn bộ app khi khôi phục từ tệp sao lưu (không cần tắt app).
class _AppRoot extends StatefulWidget {
  const _AppRoot({required this.store, required this.opened, required this.start});
  final SecureStore store;
  final OpenedDb opened;
  final (Prefs, bool) start;

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  late OpenedDb _opened = widget.opened;
  late (Prefs, bool) _start = widget.start;
  int _generation = 0;
  late Store _shop = _newStore(_opened.db);

  /// Chỉ điện thoại có cửa hàng; máy khác (desktop, test) dùng bản không kết nối.
  static Store _newStore(AppDatabase db) => Platform.isIOS || Platform.isAndroid ? IapStore(db) : const OfflineStore();

  @override
  void dispose() {
    _shop.dispose();
    super.dispose();
  }

  Future<void> _restoreFrom(String stagingPath) async {
    final path = _opened.path;
    if (path == null) return;
    await _opened.db.close();
    await replaceDatabaseFile(path, stagingPath);
    final next = await openAppDatabaseFull(widget.store);
    final start = await _prepare(widget.store, next.db);
    _shop.dispose();
    setState(() {
      _shop = _newStore(next.db);
      _opened = next;
      _start = start;
      _generation++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        secureStoreProvider.overrideWithValue(widget.store),
        databaseProvider.overrideWithValue(_opened.db),
        storeProvider.overrideWithValue(_shop),
        initialPrefsProvider.overrideWithValue(_start.$1),
        initialHasPinProvider.overrideWithValue(_start.$2),
        dbControlProvider.overrideWithValue(
          DbControl(deviceKey: _opened.key, dbPath: _opened.path, restoreFrom: _restoreFrom),
        ),
      ],
      child: const TuiAmApp(),
    );
  }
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
      home: Builder(
        builder: (context) {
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
        },
      ),
    );
  }
}
