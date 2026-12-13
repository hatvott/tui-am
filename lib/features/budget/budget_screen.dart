import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';

/// Hạn mức chi tháng: tổng và theo nhóm, so với đã chi tháng này; gợi ý từ 3 tháng trước.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final db = ref.read(databaseProvider);
    final month = ref.watch(thisMonthProvider);
    final budgets = ref.watch(budgetsProvider).value ?? const <String, int>{};
    final spentBy = {
      for (final t in ref.watch(categoryTotalsForProvider(month)).value ?? const <CategoryTotal>[]) t.categoryId: t.total
    };
    final totalSpent = spentBy.values.fold<int>(0, (a, b) => a + b);
    final cats = (ref.watch(categoriesProvider).value ?? const <Category>[])
        .where((x) => x.kind == kindExpense && (!x.hidden || budgets.containsKey(x.id)))
        .toList();
    String money(int v) => formatDong(v, locale: locale);

    Future<void> edit(String? id, String title) async {
      final key = id ?? totalBudgetKey;
      final v = await askAmount(context, title: title, initial: budgets[key], allowRemove: true);
      if (v != null) await db.setBudget(id, v);
    }

    Future<void> suggest() async {
      final s = await db.suggestBudgets(DateTime.now());
      if (!context.mounted) return;
      if (s.isEmpty) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l.suggestionNone)));
        return;
      }
      for (final e in s.entries) {
        await db.setBudget(e.key == totalBudgetKey ? null : e.key, e.value);
      }
    }

    Widget row({required String? id, required String title, String? sub, IconData? icon, required int spent}) {
      final key = id ?? totalBudgetKey;
      final limit = budgets[key];
      final ratio = limit == null ? 0.0 : spent / limit;
      final warn = limit != null && ratio >= 0.8;
      return InkWell(
        onTap: () => edit(id, title),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (icon != null) ...[
                CircleAvatar(
                    backgroundColor: c.track, foregroundColor: Theme.of(context).colorScheme.onSurface, child: Icon(icon)),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(title,
                              overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                      Text(limit == null ? l.noLimit : money(limit),
                          style: TextStyle(
                              fontFeatures: tabular, fontWeight: FontWeight.w700, color: limit == null ? c.mute : null)),
                    ]),
                    if (sub != null) Text(sub, style: Theme.of(context).textTheme.bodySmall),
                    if (limit != null) ...[
                      const SizedBox(height: 6),
                      Meter(value: ratio, color: warn ? c.chi : null),
                      const SizedBox(height: 4),
                      Text(l.spentOfLimit(money(spent), money(limit)),
                          style: TextStyle(fontSize: 13, color: warn ? c.chi : c.mute)),
                    ] else if (spent > 0)
                      Text('${l.expense}: ${money(spent)}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.budgets)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(monthTitle(l, locale, month), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Card(child: row(id: null, title: l.budgetTotal, sub: l.budgetTotalHint, spent: totalSpent)),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: suggest, icon: const Icon(Icons.auto_awesome_outlined), label: Text(l.useSuggestion)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final cat in cats)
                    row(id: cat.id, title: categoryName(l, cat), icon: categoryIcon(cat), spent: spentBy[cat.id] ?? 0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
