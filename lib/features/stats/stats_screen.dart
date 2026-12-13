import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Thống kê: chi theo danh mục trong tháng và thu/chi 12 tháng của năm.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final month = ref.watch(monthProvider);
    final now = DateTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));
    final cats = {for (final x in ref.watch(categoriesProvider).value ?? const <Category>[]) x.id: x};
    final byCat = ref.watch(categoryTotalsProvider).value ?? const <CategoryTotal>[];
    final year = ref.watch(yearMonthlyProvider).value ?? const <MonthTotals>[];
    final totalExpense = byCat.fold<int>(0, (a, b) => a + b.total);
    final yearSaved = year.fold<int>(0, (a, b) => a + b.balance);
    final maxBar = year.fold<int>(1, (a, b) => [a, b.income, b.expense].reduce((x, y) => x > y ? x : y));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            IconButton(
              tooltip: l.previousMonth,
              constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
              icon: const Icon(Icons.chevron_left),
              onPressed: () => ref.read(monthProvider.notifier).shift(-1),
            ),
            Expanded(
              child: Text(DateFormat.yMMMM(locale).format(month),
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            ),
            IconButton(
              tooltip: l.nextMonth,
              constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
              icon: const Icon(Icons.chevron_right),
              onPressed: canNext ? () => ref.read(monthProvider.notifier).shift(1) : null,
            ),
          ]),
          const SizedBox(height: 8),
          Text(l.statsByCategory, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (byCat.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text(l.statsNoData)),
            ),
          for (final t in byCat)
            if (cats[t.categoryId] case final cat?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Icon(categoryIcon(cat), size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(categoryName(l, cat), overflow: TextOverflow.ellipsis)),
                        Text(formatDong(t.total, locale: locale),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: totalExpense == 0 ? 0 : t.total / totalExpense,
                          minHeight: 10,
                          backgroundColor: c.line,
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Text('${(t.total * 100 / totalExpense).round()}%'),
                ]),
              ),
          const SizedBox(height: 24),
          Text('${l.statsYear} ${month.year}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('${l.statsSaved}: ${formatDong(yearSaved, locale: locale, sign: true)}'),
          const SizedBox(height: 12),
          if (year.length == 12)
            SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 12; i++)
                    Expanded(
                      child: Semantics(
                        label: '${i + 1}: ${l.income} ${year[i].income}, ${l.expense} ${year[i].expense}',
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                          Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                            _Bar(height: 100 * year[i].income / maxBar, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 1),
                            _Bar(height: 100 * year[i].expense / maxBar, color: Theme.of(context).colorScheme.tertiary),
                          ]),
                          const SizedBox(height: 4),
                          Text('${i + 1}', style: const TextStyle(fontSize: 11)),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Legend(color: Theme.of(context).colorScheme.primary, label: l.income),
            const SizedBox(width: 16),
            _Legend(color: Theme.of(context).colorScheme.tertiary, label: l.expense),
          ]),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, required this.color});
  final double height;
  final Color color;
  @override
  Widget build(BuildContext context) =>
      Container(width: 6, height: height < 2 && height > 0 ? 2 : height, color: color);
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 6),
        Text(label),
      ]);
}
