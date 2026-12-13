import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/wealth.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../budget/budget_screen.dart';
import '../categories/categories_screen.dart';
import '../export/export_screen.dart';
import '../pending/pending_screen.dart';
import '../settings/recurring_screen.dart';
import 'assets_screen.dart';
import 'deposits_screen.dart';
import 'gifts_screen.dart';
import 'goals_screen.dart';
import 'loans_screen.dart';

/// Tab Sổ (PA2): tài sản ròng, mục tiêu + quỹ khẩn cấp, rồi các sổ của gia đình.
class BookScreen extends ConsumerWidget {
  const BookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    String money(int v) => formatDong(v, locale: locale);
    String short(int v) => v >= 1000000
        ? '${(v / 1000000).toStringAsFixed(v % 1000000 == 0 ? 0 : 1).replaceAll('.', ',')} tr'
        : money(v);
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

    final nw = ref.watch(netWorthProvider);
    final budgets = ref.watch(budgetsProvider).value ?? const <String, int>{};
    final recurrings = ref.watch(recurringsProvider).value ?? const <Recurring>[];
    final pendings = ref.watch(pendingsProvider).value?.length ?? 0;
    final deposits = (ref.watch(depositsProvider).value ?? const <Deposit>[])
        .where((d) => d.closedAt == null)
        .toList();
    final gifts = ref.watch(giftsProvider).value ?? const <Gift>[];
    final goals = ref.watch(goalsProvider).value ?? const <Goal>[];
    final avg = ref.watch(avgExpenseProvider).value ?? 0;

    DateTime? nextMaturity;
    for (final d in deposits) {
      final m = depositMaturity(d.startDate, d.termMonths);
      if (nextMaturity == null || m.isBefore(nextMaturity)) nextMaturity = m;
    }
    final received = gifts.where((g) => !g.given).length;

    final tiles = <Widget>[
      _Tile(
        icon: Icons.paid_outlined,
        title: l.bookGoldLand,
        sub: money(nw.assets),
        onTap: () => push(const AssetsScreen()),
      ),
      _Tile(
        icon: Icons.account_balance_outlined,
        title: l.bookSavings,
        sub: nextMaturity == null
            ? l.itemCount(0)
            : l.maturityOn('${nextMaturity.day}/${nextMaturity.month}'),
        onTap: () => push(const DepositsScreen()),
      ),
      _Tile(
        icon: Icons.swap_horiz,
        title: l.bookLoans,
        sub: nw.lent > 0
            ? l.toCollect(short(nw.lent))
            : (nw.borrowed > 0 ? l.toPay(short(nw.borrowed)) : l.itemCount(0)),
        onTap: () => push(const LoansScreen()),
      ),
      _Tile(
        icon: Icons.card_giftcard_outlined,
        title: l.bookGifts,
        sub: l.giftsSummary(received, gifts.length - received),
        onTap: () => push(const GiftsScreen()),
      ),
      _Tile(
        icon: Icons.event_repeat_outlined,
        title: l.recurring,
        sub: l.itemCount(recurrings.length),
        onTap: () => push(const RecurringScreen()),
      ),
      _Tile(
        icon: Icons.download_outlined,
        title: l.bookExport,
        sub: l.exportSub,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ExportScreen())),
      ),
      _Tile(
        icon: Icons.flag_outlined,
        title: l.budgetsShort,
        sub: l.budgetCount(budgets.length),
        onTap: () => push(const BudgetScreen()),
      ),
      _Tile(
        icon: Icons.inbox_outlined,
        title: l.pendingTitle,
        sub: l.itemCount(pendings),
        onTap: () => push(const PendingScreen()),
      ),
      _Tile(
        icon: Icons.category_outlined,
        title: l.categories,
        sub: '',
        onTap: () => push(const CategoriesScreen()),
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ScreenHeader(title: l.tabBook),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => push(const AssetsScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.netWorthLabel, style: TextStyle(color: c.mute)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              money(nw.total),
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                fontFeatures: tabular,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (nw.assets > 0) '${l.bookGoldLand} ${short(nw.assets)}',
                              if (nw.deposits > 0) '${l.bookSavings} ${short(nw.deposits)}',
                              if (nw.lent > 0) l.toCollect(short(nw.lent)),
                              if (nw.borrowed > 0) l.toPay(short(nw.borrowed)),
                            ].join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => push(const GoalsScreen()),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                      child: goals.isEmpty
                          ? Row(
                              children: [
                                const Icon(Icons.savings_outlined),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(l.goalsEmpty, style: Theme.of(context).textTheme.bodySmall),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                for (final g in goals.take(3))
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                g.emergency ? l.emergencyFund : g.name,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                            Text(
                                              g.emergency && emergencyMonths(g.saved, avg) != null
                                                  ? l.emergencyMonths(
                                                      emergencyMonths(
                                                        g.saved,
                                                        avg,
                                                      )!.toString().replaceAll('.', ','),
                                                    )
                                                  : l.goalProgress(short(g.saved), short(g.target)),
                                              style: TextStyle(color: c.mute, fontFeatures: tabular),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Meter(
                                          value: g.emergency && emergencyMonths(g.saved, avg) != null
                                              ? emergencyMonths(g.saved, avg)! / 6
                                              : g.saved / g.target,
                                          color: g.emergency ? c.thu : null,
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, box) {
                    final cols = MediaQuery.textScalerOf(context).scale(16) > 20.8 ? 1 : 2;
                    final w = (box.maxWidth - 12 * (cols - 1)) / cols;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [for (final t in tiles) SizedBox(width: w, child: t)],
                    );
                  },
                ),
              ],
            ),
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Opacity(
            opacity: onTap != null ? 1 : 0.55,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: c.track,
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  child: Icon(icon),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  sub.isEmpty ? ' ' : sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
