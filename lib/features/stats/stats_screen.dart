import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/trend.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';

/// Thống kê: tổng chi tháng so với tháng trước, tỷ lệ để dành, chi theo danh mục, thu/chi 12 tháng.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int? _bar; // tháng đang chạm (0..11)

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final month = ref.watch(monthProvider);
    final prev = DateTime(month.year, month.month - 1);
    final now = DateTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));
    final cats = {for (final x in ref.watch(categoriesProvider).value ?? const <Category>[]) x.id: x};
    final byCat = ref.watch(categoryTotalsProvider).value ?? const <CategoryTotal>[];
    final totals = ref.watch(monthTotalsProvider).value ?? const MonthTotals(income: 0, expense: 0);
    final prevTotals = ref.watch(monthTotalsForProvider(prev)).value ?? const MonthTotals(income: 0, expense: 0);
    final year = ref.watch(yearMonthlyProvider).value ?? const <MonthTotals>[];
    final yearSaved = year.fold<int>(0, (a, b) => a + b.balance);
    final maxBar = year.fold<int>(1, (a, b) => [a, b.income, b.expense].reduce((x, y) => x > y ? x : y));
    String money(int v, {bool sign = false}) => formatDong(v, locale: locale, sign: sign);

    String? compare;
    if (prevTotals.expense > 0 && totals.expense > 0) {
      final pct = ((totals.expense - prevTotals.expense) * 100 / prevTotals.expense).round();
      compare = pct > 0 ? l.statsUp(pct) : (pct < 0 ? l.statsDown(-pct) : l.statsSame);
    }
    final shifts = categoryShifts(
      current: {for (final t in byCat) t.categoryId: t.total},
      previous: [
        for (var i = 1; i <= 3; i++)
          {
            for (final t in ref.watch(categoryTotalsForProvider(DateTime(month.year, month.month - i))).value ??
                const <CategoryTotal>[])
              t.categoryId: t.total
          }
      ],
      monthDone: DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month)) ||
          DateTime(month.year, month.month) .isBefore(DateTime(now.year, now.month)),
    );
    final saveRate = totals.income > 0 ? (totals.balance * 100 / totals.income).round() : null;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ScreenHeader(title: l.tabStats),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: MonthSwitcher(
              label: monthTitle(l, locale, month),
              canNext: canNext,
              onShift: (d) => setState(() {
                _bar = null;
                ref.read(monthProvider.notifier).shift(d);
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.statsMonthExpense, style: TextStyle(color: c.mute)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(money(-totals.expense),
                              style: TextStyle(
                                  fontSize: 34, fontWeight: FontWeight.w800, fontFeatures: tabular, color: c.chi)),
                        ),
                        if (compare != null) ...[
                          const SizedBox(height: 4),
                          Text(compare, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                        if (saveRate != null) ...[
                          const SizedBox(height: 2),
                          Text(l.statsSaveRate(saveRate),
                              style: TextStyle(fontWeight: FontWeight.w600, color: saveRate >= 0 ? c.thu : c.chi)),
                        ],
                      ],
                    ),
                  ),
                ),
                for (final sh in shifts)
                  if (cats[sh.categoryId] case final cat?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        sh.isUp
                            ? l.statsShiftUp(categoryName(l, cat), sh.pct)
                            : l.statsShiftDown(categoryName(l, cat), -sh.pct),
                        style: TextStyle(fontWeight: FontWeight.w600, color: sh.isUp ? c.chi : c.thu),
                      ),
                    ),
                SectionTitle(l.statsByCategory),
                if (byCat.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text(l.statsNoData, style: TextStyle(color: c.mute))),
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                        children: [
                          for (final t in byCat)
                            if (cats[t.categoryId] case final cat?)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(children: [
                                  Icon(categoryIcon(cat), size: 24),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                      Row(children: [
                                        Expanded(
                                            child: Text(categoryName(l, cat),
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontWeight: FontWeight.w600))),
                                        Text(money(t.total),
                                            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
                                        SizedBox(
                                          width: 48,
                                          child: Text('${(t.total * 100 / totals.expense.clamp(1, 1 << 62)).round()}%',
                                              textAlign: TextAlign.right,
                                              style: TextStyle(color: c.mute, fontFeatures: tabular)),
                                        ),
                                      ]),
                                      const SizedBox(height: 6),
                                      Meter(value: totals.expense == 0 ? 0 : t.total / totals.expense, color: c.chi, height: 8),
                                    ]),
                                  ),
                                ]),
                              ),
                        ],
                      ),
                    ),
                  ),
                SectionTitle('${l.statsYear} ${month.year}'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('${l.statsSaved}: ${money(yearSaved, sign: true)}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        if (year.length == 12)
                          SizedBox(
                            height: 150,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var i = 0; i < 12; i++)
                                  Expanded(
                                    child: Semantics(
                                      button: true,
                                      label: l.statsBarDetail(i + 1, money(year[i].income), money(year[i].expense)),
                                      excludeSemantics: true,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => setState(() => _bar = _bar == i ? null : i),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: _bar == i ? c.track : null,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                                            Row(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  _Bar(height: 110 * year[i].income / maxBar, color: c.thu),
                                                  const SizedBox(width: 2),
                                                  _Bar(height: 110 * year[i].expense / maxBar, color: c.chi),
                                                ]),
                                            const SizedBox(height: 4),
                                            Text('${i + 1}',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: i + 1 == month.month ? FontWeight.w800 : null)),
                                          ]),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          _bar == null || year.length != 12
                              ? l.statsTapBar
                              : l.statsBarDetail(_bar! + 1, money(year[_bar!].income), money(year[_bar!].expense)),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _bar == null ? c.mute : null, fontWeight: _bar == null ? null : FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          _Legend(color: c.thu, label: l.income),
                          const SizedBox(width: 16),
                          _Legend(color: c.chi, label: l.expense),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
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
  Widget build(BuildContext context) => Container(
        width: 9,
        height: height < 3 && height > 0 ? 3 : height,
        decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label),
      ]);
}
