import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notif_sync.dart';
import '../../core/theme.dart';
import '../../providers.dart';
import '../../l10n/app_localizations.dart';
import '../quick_add/quick_add_screen.dart';
import '../book/book_screen.dart';
import '../stats/stats_screen.dart';
import '../transactions/transactions_screen.dart';
import 'home_screen.dart';

/// Khung chính PA2: Trang chủ, Giao dịch, nút + ở giữa, Thống kê, Sổ (lỗi #1 rà soát).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _drain();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _drain();
  }

  /// Mở app hoặc quay lại: nhận thông báo ngân hàng đã chờ ở phía native thành nháp (YC-11).
  Future<void> _drain() =>
      drainNotifications(ref.read(databaseProvider), ref.read(prefsProvider));

  int _index = 0;
  final _searchSignal = ValueNotifier<int>(0);

  void _openQuickAdd() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const QuickAddScreen(),
      ),
    );
  }

  void _go(int i) => setState(() => _index = i);

  /// Trang chủ bấm Tìm: sang tab Giao dịch và mở ô tìm.
  void _openSearch() {
    _go(1);
    _searchSignal.value++;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchSignal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    Widget item(int i, IconData icon, IconData selected, String label) =>
        Expanded(
          child: _NavItem(
            icon: icon,
            selectedIcon: selected,
            label: label,
            selected: _index == i,
            onTap: () => _go(i),
          ),
        );
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onSeeAll: () => _go(1), onSearch: _openSearch),
          TransactionsScreen(searchSignal: _searchSignal),
          const StatsScreen(),
          const BookScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.textScalerOf(context).scale(12) > 14
                ? 84 + MediaQuery.textScalerOf(context).scale(12)
                : 76,
            child: Row(
              children: [
                item(0, Icons.home_outlined, Icons.home, l.tabHome),
                item(
                  1,
                  Icons.receipt_long_outlined,
                  Icons.receipt_long,
                  l.tabTransactions,
                ),
                Expanded(
                  child: Center(
                    child: Semantics(
                      button: true,
                      label: l.addTransaction,
                      excludeSemantics: true,
                      child: Material(
                        color: Theme.of(context).colorScheme.primary,
                        shape: CircleBorder(
                          side: BorderSide(color: c.accBorder, width: 3),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _openQuickAdd,
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: Icon(
                              Icons.add,
                              size: 34,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                item(2, Icons.bar_chart_outlined, Icons.bar_chart, l.tabStats),
                item(3, Icons.menu_book_outlined, Icons.menu_book, l.tabBook),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon, selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: selected
                  ? BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    )
                  : null,
              child: Icon(
                selected ? selectedIcon : icon,
                color: selected ? Theme.of(context).colorScheme.onPrimary : ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
