import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../budget/budget_screen.dart';
import '../categories/categories_screen.dart';
import '../pending/pending_screen.dart';
import '../settings/recurring_screen.dart';

/// Tab Sổ: lối vào các sổ của gia đình. Tài sản ròng, vàng/đất, tiết kiệm, vay, hiếu hỷ, mục tiêu
/// làm ở Mốc 3; xuất báo cáo ở Mốc 4 (hiện "Sắp có").
class BookScreen extends ConsumerWidget {
  const BookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final budgets = ref.watch(budgetsProvider).value ?? const <String, int>{};
    final recurrings = ref.watch(recurringsProvider).value ?? const <Recurring>[];
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));
    final limitCount = budgets.keys.where((k) => k != totalBudgetKey).length + (budgets.containsKey(totalBudgetKey) ? 1 : 0);

    final tiles = <Widget>[
      _Tile(icon: Icons.flag_outlined, title: l.budgets, sub: l.budgetCount(limitCount), onTap: () => push(const BudgetScreen())),
      _Tile(
          icon: Icons.event_repeat_outlined,
          title: l.recurring,
          sub: l.itemCount(recurrings.length),
          onTap: () => push(const RecurringScreen())),
      _Tile(
          icon: Icons.inbox_outlined,
          title: l.pendingTitle,
          sub: l.itemCount(ref.watch(pendingsProvider).value?.length ?? 0),
          onTap: () => push(const PendingScreen())),
      _Tile(icon: Icons.paid_outlined, title: l.bookGoldLand, sub: l.comingSoon),
      _Tile(icon: Icons.account_balance_outlined, title: l.bookSavings, sub: l.comingSoon),
      _Tile(icon: Icons.swap_horiz, title: l.bookLoans, sub: l.comingSoon),
      _Tile(icon: Icons.card_giftcard_outlined, title: l.bookGifts, sub: l.comingSoon),
      _Tile(icon: Icons.savings_outlined, title: l.bookGoals, sub: l.comingSoon),
      _Tile(icon: Icons.download_outlined, title: l.bookExport, sub: '${l.exportSub} · ${l.comingSoon}'),
      _Tile(icon: Icons.category_outlined, title: l.categories, sub: '', onTap: () => push(const CategoriesScreen())),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ScreenHeader(title: l.tabBook),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(builder: (context, box) {
              final cols = MediaQuery.textScalerOf(context).scale(16) > 20.8 ? 1 : 2;
              final w = (box.maxWidth - 12 * (cols - 1)) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [for (final t in tiles) SizedBox(width: w, child: t)],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.sub, this.onTap});
  final IconData icon;
  final String title, sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Opacity(
            opacity: enabled ? 1 : 0.55,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                    backgroundColor: c.track, foregroundColor: Theme.of(context).colorScheme.onSurface, child: Icon(icon)),
                const SizedBox(height: 12),
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sub.isEmpty ? ' ' : sub, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
