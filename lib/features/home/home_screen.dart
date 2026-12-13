import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../settings/settings_screen.dart';
import '../transactions/transaction_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onSeeAll});
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final totals = ref.watch(monthTotalsProvider).value ??
        const MonthTotals(income: 0, expense: 0);
    final recent = ref.watch(recentTransactionsProvider).value ?? const <Transaction>[];
    final cats = {for (final c in ref.watch(categoriesProvider).value ?? const <Category>[]) c.id: c};
    final c = context.colors;
    final monthLabel = DateFormat.yMMMM(locale).format(now);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.appName, style: Theme.of(context).textTheme.headlineMedium),
              ),
              IconButton(
                tooltip: l.settings,
                constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l.thisMonth} · $monthLabel', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(l.balanceLeft, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  Text(
                    formatDong(totals.balance, locale: locale),
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700, fontFeatures: tabular),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, box) {
            final tight = MediaQuery.textScalerOf(context).scale(16) > 20.8; // chữ >= x1,3: xếp dọc
            final income = _Stat(label: l.income, value: totals.income, color: c.thu, plus: true, locale: locale);
            final expense = _Stat(label: l.expense, value: totals.expense, color: c.chi, plus: false, locale: locale);
            return tight
                ? Column(children: [income, const SizedBox(height: 12), expense])
                : Row(children: [
                    Expanded(child: income),
                    const SizedBox(width: 12),
                    Expanded(child: expense),
                  ]);
          }),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(l.recent, style: Theme.of(context).textTheme.titleMedium)),
              TextButton(onPressed: onSeeAll, child: Text(l.seeAll)),
            ],
          ),
          if (recent.isEmpty)
            _Empty(title: l.emptyTitle, body: l.emptyBody)
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    for (final t in recent) TransactionTile(tx: t, category: cats[t.categoryId]),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 16, color: c.mute),
              const SizedBox(width: 6),
              Flexible(child: Text(l.privacyNote, style: Theme.of(context).textTheme.bodySmall)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color, required this.plus, required this.locale});
  final String label;
  final int value;
  final Color? color;
  final bool plus;
  final String locale;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              formatDong(plus ? value : -value, locale: locale, sign: plus && value > 0),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                fontFeatures: tabular,
                color: color ?? Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.body});
  final String title, body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.savings_outlined, size: 48, color: context.colors.mute),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(body, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
