import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import 'transaction_tile.dart';

/// Danh sách giao dịch theo tháng, nhóm theo ngày; vuốt để xoá có Hoàn tác.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final month = ref.watch(monthProvider);
    final txs = ref.watch(monthTransactionsProvider).value ?? const <Transaction>[];
    final cats = {for (final c in ref.watch(categoriesProvider).value ?? const <Category>[]) c.id: c};
    final totals = ref.watch(monthTotalsProvider).value ?? const MonthTotals(income: 0, expense: 0);
    final now = DateTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));

    // nhóm theo ngày (danh sách đã sắp mới nhất trước)
    final groups = <DateTime, List<Transaction>>{};
    for (final t in txs) {
      final d = DateTime(t.occurredAt.year, t.occurredAt.month, t.occurredAt.day);
      groups.putIfAbsent(d, () => []).add(t);
    }
    final days = groups.keys.toList();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: l.previousMonth,
                  constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => ref.read(monthProvider.notifier).shift(-1),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
                  icon: const Icon(Icons.chevron_right),
                  onPressed: canNext ? () => ref.read(monthProvider.notifier).shift(1) : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Wrap(
              spacing: 16,
              children: [
                Text('${l.income}: ${formatDong(totals.income, locale: locale, sign: true)}',
                    style: TextStyle(color: context.colors.thu, fontWeight: FontWeight.w700)),
                Text('${l.expense}: ${formatDong(-totals.expense, locale: locale)}',
                    style: TextStyle(color: context.colors.chi, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Expanded(
            child: txs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.savings_outlined, size: 48, color: context.colors.mute),
                          const SizedBox(height: 12),
                          Text(l.emptyTitle, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(l.emptyBody,
                              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      for (final d in days) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 4),
                          child: Text(
                            DateFormat.MMMEd(locale).format(d),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (final t in groups[d]!)
                                Dismissible(
                                  key: ValueKey(t.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    color: context.colors.track,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(horizontal: 24),
                                    child: const Icon(Icons.delete_outline),
                                  ),
                                  onDismissed: (_) {
                                    final db = ref.read(databaseProvider);
                                    db.softDelete(t.id);
                                    ScaffoldMessenger.of(context)
                                      ..clearSnackBars()
                                      ..showSnackBar(SnackBar(
                                        content: Text(l.deleted),
                                        duration: const Duration(seconds: 5),
                                        action: SnackBarAction(
                                            label: l.undo, onPressed: () => db.restore(t.id)),
                                      ));
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: TransactionTile(tx: t, category: cats[t.categoryId]),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
