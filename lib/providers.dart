import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/biometrics.dart';
import 'core/pin.dart';
import 'core/notif_sync.dart';
import 'core/prefs.dart';
import 'core/secure_store.dart';
import 'core/store.dart';
import 'core/wealth.dart';
import 'data/database.dart';

// Các provider này được main() ghi đè bằng giá trị thật (và test ghi đè bằng bản giả).
final secureStoreProvider = Provider<SecureStore>((ref) => throw UnimplementedError());
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
final initialHasPinProvider = Provider<bool>((ref) => false);
final initialPrefsProvider = Provider<Prefs>((ref) => const Prefs());

/// Điều khiển DB đang mở: khoá, đường dẫn tệp, và mở lại sau khi khôi phục.
class DbControl {
  const DbControl({this.deviceKey, this.dbPath, this.restoreFrom});
  final String? deviceKey;
  final String? dbPath;

  /// Đóng DB, thay bằng tệp đã chuẩn bị ở [stagingPath], mở lại toàn app.
  final Future<void> Function(String stagingPath)? restoreFrom;
}

final dbControlProvider = Provider<DbControl>((ref) => const DbControl());
final biometricsProvider = Provider<Biometrics>((ref) => PlatformBiometrics());

final pinServiceProvider = Provider<PinService>((ref) => PinService(ref.watch(secureStoreProvider)));

class PrefsNotifier extends Notifier<Prefs> {
  @override
  Prefs build() => ref.read(initialPrefsProvider);

  AppDatabase get _db => ref.read(databaseProvider);

  Future<void> setLanguage(String? code) async {
    state = code == null ? state.copyWith(clearLanguage: true) : state.copyWith(languageCode: code);
    await _db.setSetting('lang', code ?? 'system');
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _db.setSetting('theme', mode.name);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await _db.setSetting('textScale', scale.toString());
  }

  /// Rút đồng ý: tắt công tắc là app ngừng đọc ngay (YC-11).
  Future<void> setNotifEnabled(bool on) async {
    state = state.copyWith(notifEnabled: on);
    await _db.setSetting('notifEnabled', on ? '1' : '0');
    unawaited(pushNotifConfig(state));
  }

  Future<void> setNotifPackages(Set<String> pkgs) async {
    state = state.copyWith(notifPackages: pkgs);
    await _db.setSetting('notifPackages', pkgs.join(','));
    unawaited(pushNotifConfig(state));
  }
}

final prefsProvider = NotifierProvider<PrefsNotifier, Prefs>(PrefsNotifier.new);

final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(databaseProvider).watchCategories(),
);

/// Tháng đang xem (ngày 1, giờ 0).
class MonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final n = DateTime.now();
    return DateTime(n.year, n.month);
  }

  void shift(int delta) => state = DateTime(state.year, state.month + delta);
}

final monthProvider = NotifierProvider<MonthNotifier, DateTime>(MonthNotifier.new);

final monthTotalsProvider = StreamProvider<MonthTotals>(
  (ref) => ref.watch(databaseProvider).watchMonthTotals(ref.watch(monthProvider)),
);

/// Tháng hiện tại theo đồng hồ máy (Trang chủ, Nhập nhanh luôn dùng tháng này).
final thisMonthProvider = Provider<DateTime>((ref) {
  final n = DateTime.now();
  return DateTime(n.year, n.month);
});

final monthTotalsForProvider = StreamProvider.family<MonthTotals, DateTime>(
  (ref, m) => ref.watch(databaseProvider).watchMonthTotals(m),
);

final categoryTotalsForProvider = StreamProvider.family<List<CategoryTotal>, DateTime>(
  (ref, m) => ref.watch(databaseProvider).watchCategoryTotals(m),
);

final budgetsProvider = StreamProvider<Map<String, int>>((ref) => ref.watch(databaseProvider).watchBudgets());

/// Mọi giao dịch (dùng khi tìm kiếm).
final allTransactionsProvider = StreamProvider<List<Transaction>>(
  (ref) => ref.watch(databaseProvider).watchTransactions(),
);

/// Mẫu nhanh, tính lại mỗi khi có giao dịch mới.
final templatesProvider = FutureProvider<List<QuickTemplate>>((ref) {
  ref.watch(recentTransactionsProvider);
  return ref.watch(databaseProvider).suggestTemplates();
});

final monthTransactionsProvider = StreamProvider<List<Transaction>>((ref) {
  final m = ref.watch(monthProvider);
  return ref.watch(databaseProvider).watchTransactions(from: m, to: DateTime(m.year, m.month + 1));
});

final recentTransactionsProvider = StreamProvider<List<Transaction>>(
  (ref) => ref.watch(databaseProvider).watchTransactions(limit: 5),
);

final categoryTotalsProvider = StreamProvider<List<CategoryTotal>>(
  (ref) => ref.watch(databaseProvider).watchCategoryTotals(ref.watch(monthProvider)),
);

final yearMonthlyProvider = StreamProvider<List<MonthTotals>>(
  (ref) => ref.watch(databaseProvider).watchYearMonthly(ref.watch(monthProvider).year),
);

final recurringsProvider = StreamProvider<List<Recurring>>(
  (ref) => ref.watch(databaseProvider).watchRecurrings(),
);

final pendingsProvider = StreamProvider<List<Pending>>((ref) => ref.watch(databaseProvider).watchPendings());

// ---- Sổ ----
final assetsProvider = StreamProvider<List<Asset>>((ref) => ref.watch(databaseProvider).watchAssets());
final goldPricesProvider = StreamProvider<List<GoldPrice>>((ref) => ref.watch(databaseProvider).watchGoldPrices(limit: 60));
final depositsProvider = StreamProvider<List<Deposit>>((ref) => ref.watch(databaseProvider).watchDeposits());
final loansProvider = StreamProvider<List<LoanWithRemaining>>(
  (ref) => ref.watch(databaseProvider).watchLoans(),
);
final giftsProvider = StreamProvider<List<Gift>>((ref) => ref.watch(databaseProvider).watchGifts());
final goalsProvider = StreamProvider<List<Goal>>((ref) => ref.watch(databaseProvider).watchGoals());

/// Chi trung bình 3 tháng đủ trước (cho quỹ khẩn cấp), tính lại khi có giao dịch mới.
final avgExpenseProvider = FutureProvider<int>((ref) {
  ref.watch(recentTransactionsProvider);
  return ref.watch(databaseProvider).avgMonthlyExpense(DateTime.now());
});

final netWorthProvider = Provider<NetWorth>((ref) {
  final today = DateTime.now();
  final a = ref.watch(assetsProvider).value ?? const <Asset>[];
  final d = ref.watch(depositsProvider).value ?? const <Deposit>[];
  final l = ref.watch(loansProvider).value ?? const <LoanWithRemaining>[];
  return NetWorth(
    assets: a.fold(0, (s, x) => s + assetValue(x.quantity, x.unitPrice)),
    deposits: d
        .where((x) => x.closedAt == null)
        .fold(
          0,
          (s, x) =>
              s + x.principal + depositAccrued(x.principal, x.ratePercent, x.startDate, x.termMonths, today),
        ),
    lent: l.where((x) => x.loan.lent && x.remaining > 0).fold(0, (s, x) => s + x.remaining),
    borrowed: l.where((x) => !x.loan.lent && x.remaining > 0).fold(0, (s, x) => s + x.remaining),
  );
});

// ---- Premium ----
final storeProvider = Provider<Store>((ref) => const OfflineStore());

final premiumProvider = StreamProvider<bool>(
    (ref) => ref.watch(databaseProvider).watchSetting(premiumKey).map((v) => v == '1'));
