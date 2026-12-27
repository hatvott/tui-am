import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/budget.dart';
import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/schedule.dart';
import '../../core/theme.dart';
import '../../core/wealth.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../about/data_screen.dart';
import '../backup/backup_screen.dart';
import '../budget/budget_screen.dart';
import '../pending/pending_screen.dart';
import '../quick_add/quick_add_screen.dart';
import '../settings/settings_screen.dart';
import '../transactions/transaction_tile.dart';

/// Trang chủ PA2 "Ngân sách tháng": còn được chi bao nhiêu, mỗi ngày bao nhiêu,
/// nhóm chi chính so với hạn mức, khoản sắp đến hạn, khoản gần đây.
/// Mốc sao lưu gần nhất (đọc từ cài đặt).
final lastBackupProvider = StreamProvider<String?>(
  (ref) => ref.watch(databaseProvider).watchSetting(lastBackupKey),
);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onSeeAll, this.onSearch});
  final VoidCallback onSeeAll;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    final now = DateTime.now();
    final month = ref.watch(thisMonthProvider);
    final totals = ref.watch(monthTotalsForProvider(month)).value ?? const MonthTotals(income: 0, expense: 0);
    final byCat = ref.watch(categoryTotalsForProvider(month)).value ?? const <CategoryTotal>[];
    final budgets = ref.watch(budgetsProvider).value ?? const <String, int>{};
    final recent = ref.watch(recentTransactionsProvider).value ?? const <Transaction>[];
    final recurrings = ref.watch(recurringsProvider).value ?? const <Recurring>[];
    final cats = {for (final x in ref.watch(categoriesProvider).value ?? const <Category>[]) x.id: x};
    String money(int v, {bool sign = false}) => formatDong(v, locale: locale, sign: sign);

    void openBudgets() =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BudgetScreen()));

    // Nhóm chi chính: nhóm có hạn mức (tỷ lệ cao trước), nếu chưa đặt thì 3 nhóm chi nhiều nhất.
    final spentBy = {for (final t in byCat) t.categoryId: t.total};
    final limited = budgets.keys.where((k) => k != totalBudgetKey && cats.containsKey(k)).toList()
      ..sort((a, b) => ((spentBy[b] ?? 0) / budgets[b]!).compareTo((spentBy[a] ?? 0) / budgets[a]!));
    final groups = limited.isNotEmpty
        ? limited.take(3).toList()
        : byCat.take(3).map((e) => e.categoryId).toList();

    final today = DateTime(now.year, now.month, now.day);
    String dm(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
    // Sắp đến hạn trong 10 ngày: khoản định kỳ, sổ tiết kiệm đáo hạn, khoản vay đến hạn (nhắc ngay trong app,
    // không dùng thông báo hệ thống).
    final upcoming = <_Due>[
      for (final r in recurrings)
        if (nextDue(r, today) case final d? when d.difference(today).inDays <= 10)
          _Due(
            date: d,
            icon: cats[r.categoryId] == null ? Icons.event_repeat : categoryIcon(cats[r.categoryId]!),
            title: r.note.isNotEmpty
                ? r.note
                : (cats[r.categoryId] == null ? '' : categoryName(l, cats[r.categoryId]!)),
            sub: l.recurringOn(dm(d)),
            amount: money(r.kind == kindIncome ? r.amount : -r.amount, sign: true),
            income: r.kind == kindIncome,
          ),
      for (final dep in ref.watch(depositsProvider).value ?? const <Deposit>[])
        if (dep.closedAt == null)
          if (depositMaturity(dep.startDate, dep.termMonths) case final d
              when d.difference(today).inDays <= 10)
            _Due(
              date: d,
              icon: Icons.account_balance_outlined,
              title: '${l.bookSavings} ${dep.bank}',
              sub: l.maturityOn(dm(d)),
              amount: money(
                dep.principal + depositInterest(dep.principal, dep.ratePercent, dep.termMonths),
                sign: true,
              ),
              income: true,
            ),
      for (final x in ref.watch(loansProvider).value ?? const <LoanWithRemaining>[])
        if (x.remaining > 0 && x.loan.dueDate != null && x.loan.dueDate!.difference(today).inDays <= 10)
          _Due(
            date: x.loan.dueDate!,
            icon: Icons.swap_horiz,
            title: x.loan.person,
            sub: x.loan.dueDate!.isBefore(today) ? l.overdue : l.dueOn(dm(x.loan.dueDate!)),
            amount: money(x.loan.lent ? x.remaining : -x.remaining, sign: true),
            income: x.loan.lent,
          ),
    ]..sort((a, b) => a.date.compareTo(b.date));

    final total = budgets[totalBudgetKey];
    final pendingCount = ref.watch(pendingsProvider).value?.length ?? 0;
    final remindBackup = needsBackupReminder(
      ref.watch(lastBackupProvider).value,
      ref.watch(allTransactionsProvider).value?.length ?? 0,
      now,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
        children: [
          ScreenHeader(
            title: l.appName,
            subtitle: Text(monthTitle(l, locale, month), style: TextStyle(color: c.mute, fontSize: 15)),
            actions: [
              HeaderIcon(icon: Icons.search, tooltip: l.search, onPressed: onSearch),
              HeaderIcon(
                icon: Icons.settings_outlined,
                tooltip: l.settings,
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (total != null)
                  _BudgetHero(
                    status: BudgetStatus.of(limit: total, spent: totals.expense, today: today),
                    money: money,
                  )
                else
                  _BalanceHero(balance: totals.balance, money: money, onSetBudget: openBudgets),
                const SizedBox(height: 12),
                _TwoStats(
                  left: _Stat(label: l.income, value: money(totals.income, sign: true), color: c.thu),
                  right: total != null
                      ? _Stat(label: l.savedLabel, value: money(totals.balance), color: null)
                      : _Stat(label: l.expense, value: money(-totals.expense), color: c.chi),
                ),
                if (pendingCount > 0) ...[
                  const SizedBox(height: 12),
                  Material(
                    color: c.coin.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(kRadius),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(kRadius),
                      onTap: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => const PendingScreen())),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            const Icon(Icons.inbox_outlined),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l.pendingBanner(pendingCount),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(l.view, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (groups.isNotEmpty) ...[
                  SectionTitle(
                    l.mainGroups,
                    action: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      onPressed: openBudgets,
                      child: Text('${l.editLimits} ›'),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        children: [
                          for (final id in groups)
                            _GroupRow(
                              name: categoryName(l, cats[id]!),
                              spent: spentBy[id] ?? 0,
                              limit: budgets[id],
                              share: totals.expense == 0 ? 0 : (spentBy[id] ?? 0) / totals.expense,
                              money: money,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (upcoming.isNotEmpty) ...[
                  SectionTitle(l.upcoming),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Column(
                        children: [
                          for (final u in upcoming.take(4))
                            _UpcomingRow(
                              icon: u.icon,
                              title: u.title,
                              sub: u.sub,
                              amount: u.amount,
                              color: u.income ? c.thu : c.chi,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (remindBackup) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.backup_outlined),
                              const SizedBox(width: 12),
                              Expanded(child: Text(l.backupReminder)),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.of(
                                context,
                              ).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
                              child: Text(l.backupNow),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                SectionTitle(
                  l.recent,
                  action: TextButton(onPressed: onSeeAll, child: Text(l.seeAll)),
                ),
                if (recent.isEmpty)
                  _Empty(title: l.emptyTitle, body: l.emptyBody)
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Column(
                        children: [
                          for (final t in recent)
                            InkWell(
                              onTap: () => openEditTransaction(context, t),
                              child: TransactionTile(tx: t, category: cats[t.categoryId]),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DataScreen())),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, size: 16, color: c.mute),
                        const SizedBox(width: 6),
                        Flexible(child: Text(l.privacyNote, style: Theme.of(context).textTheme.bodySmall)),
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

class _Due {
  const _Due({
    required this.date,
    required this.icon,
    required this.title,
    required this.sub,
    required this.amount,
    required this.income,
  });
  final DateTime date;
  final IconData icon;
  final String title, sub, amount;
  final bool income;
}

class _BudgetHero extends StatelessWidget {
  const _BudgetHero({required this.status, required this.money});
  final BudgetStatus status;
  final String Function(int, {bool sign}) money;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final over = status.remaining < 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.spendLeft, style: TextStyle(fontSize: 15, color: c.mute)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                money(status.remaining),
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabular,
                  color: over ? c.chi : null,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Meter(value: status.ratio, color: status.level == BudgetLevel.ok ? null : c.chi, height: 12),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 4,
              spacing: 12,
              children: [
                Text(
                  l.spentOfLimit(money(status.spent), money(status.limit)),
                  style: TextStyle(color: c.mute),
                ),
                Text(
                  over ? l.overBudget(money(-status.remaining)) : l.perDay(money(status.perDay)),
                  style: TextStyle(fontWeight: FontWeight.w700, color: over ? c.chi : null),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.balance, required this.money, required this.onSetBudget});
  final int balance;
  final String Function(int, {bool sign}) money;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l.thisMonth} · ${l.balanceLeft}', style: TextStyle(fontSize: 15, color: c.mute)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                money(balance),
                style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700, fontFeatures: tabular),
              ),
            ),
            const SizedBox(height: 8),
            Text(l.setBudgetCta, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onSetBudget,
              icon: const Icon(Icons.flag_outlined),
              label: Text(l.setBudget),
            ),
          ],
        ),
      ),
    );
  }
}

class _TwoStats extends StatelessWidget {
  const _TwoStats({required this.left, required this.right});
  final Widget left, right;

  @override
  Widget build(BuildContext context) {
    final tight = MediaQuery.textScalerOf(context).scale(16) > 20.8; // chữ >= x1,3: xếp dọc
    return tight
        ? Column(children: [left, const SizedBox(height: 12), right])
        : Row(
            children: [
              Expanded(child: left),
              const SizedBox(width: 12),
              Expanded(child: right),
            ],
          );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label, value;
  final Color? color;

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
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabular,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({
    required this.name,
    required this.spent,
    required this.limit,
    required this.share,
    required this.money,
  });
  final String name;
  final int spent;
  final int? limit;
  final double share;
  final String Function(int, {bool sign}) money;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ratio = limit == null ? share : spent / limit!;
    final warn = limit != null && ratio >= 0.8;
    final amounts = limit == null
        ? money(spent)
        : '${formatDong(spent).replaceAll('đ', '')} / ${money(limit!)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                amounts,
                style: TextStyle(fontFeatures: tabular, color: warn ? c.chi : c.mute),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Meter(value: ratio, color: warn ? c.chi : null),
        ],
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.amount,
    required this.color,
  });
  final IconData icon;
  final String title, sub, amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: context.colors.track,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
            child: Icon(icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(sub, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular, color: color),
          ),
        ],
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
