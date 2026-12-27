import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/search.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../quick_add/quick_add_screen.dart';
import 'transaction_tile.dart';

/// Giao dịch theo tháng, nhóm theo ngày; tìm (mọi tháng, không dấu), lọc thu/chi và danh mục;
/// chạm để sửa, vuốt để xoá có Hoàn tác.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key, this.searchSignal});

  /// Tăng giá trị để mở ô tìm (từ nút Tìm ở Trang chủ).
  final ValueListenable<int>? searchSignal;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  bool _searching = false;
  int? _kind; // null = tất cả
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    widget.searchSignal?.addListener(_openSearch);
  }

  @override
  void dispose() {
    widget.searchSignal?.removeListener(_openSearch);
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  void _closeSearch() {
    _query.clear();
    _focus.unfocus();
    setState(() => _searching = false);
  }

  Future<void> _pickCategory(List<Category> cats) async {
    final l = AppL10n.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in cats)
              ListTile(
                leading: Icon(categoryIcon(c)),
                title: Text(categoryName(l, c)),
                selected: c.id == _categoryId,
                onTap: () => Navigator.pop(ctx, c.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _categoryId = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    final month = ref.watch(monthProvider);
    final q = _query.text;
    final searchingAll = _searching && foldVi(q).isNotEmpty;
    final source = searchingAll
        ? (ref.watch(allTransactionsProvider).value ?? const <Transaction>[])
        : (ref.watch(monthTransactionsProvider).value ?? const <Transaction>[]);
    final allCats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final cats = {for (final x in allCats) x.id: x};
    final now = DateTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));

    final txs = [
      for (final t in source)
        if ((_kind == null || t.kind == _kind) &&
            (_categoryId == null || t.categoryId == _categoryId) &&
            (!searchingAll ||
                matchesQuery(q,
                    note: t.note,
                    categoryName: cats[t.categoryId] == null ? '' : categoryName(l, cats[t.categoryId]!),
                    amount: t.amount)))
          t,
    ];
    var income = 0, expense = 0;
    for (final t in txs) {
      if (t.kind == kindIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    final groups = <DateTime, List<Transaction>>{};
    for (final t in txs) {
      groups.putIfAbsent(DateTime(t.occurredAt.year, t.occurredAt.month, t.occurredAt.day), () => []).add(t);
    }
    final filterCats = allCats.where((x) => _kind == null || x.kind == _kind).toList();

    return SafeArea(
      child: Column(
        children: [
          if (_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _query,
                    focusNode: _focus,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchHint, isDense: true),
                  ),
                ),
                HeaderIcon(icon: Icons.close, tooltip: l.close, onPressed: _closeSearch),
              ]),
            )
          else
            ScreenHeader(
              title: l.tabTransactions,
              actions: [HeaderIcon(icon: Icons.search, tooltip: l.search, onPressed: _openSearch)],
            ),
          if (!searchingAll)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: MonthSwitcher(
                label: monthTitle(l, locale, month),
                canNext: canNext,
                onShift: (d) => ref.read(monthProvider.notifier).shift(d),
              ),
            ),
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(52),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                for (final (k, label) in [(null, l.all), (kindExpense, l.expense), (kindIncome, l.income)])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      showCheckmark: false,
                      selected: _kind == k,
                      label: Text(label),
                      onSelected: (_) => setState(() {
                        _kind = k;
                        if (k != null && _categoryId != null && cats[_categoryId!]?.kind != k) _categoryId = null;
                      }),
                    ),
                  ),
                if (_categoryId != null && cats[_categoryId] != null)
                  InputChip(
                    avatar: Icon(categoryIcon(cats[_categoryId]!), size: 18),
                    label: Text(categoryName(l, cats[_categoryId]!)),
                    onPressed: () => _pickCategory(filterCats),
                    onDeleted: () => setState(() => _categoryId = null),
                    deleteButtonTooltipMessage: l.clearFilter,
                  )
                else
                  ActionChip(
                    avatar: const Icon(Icons.filter_list, size: 18),
                    label: Text(l.filterCategory),
                    onPressed: () => _pickCategory(filterCats),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
            child: Wrap(
              spacing: 16,
              children: [
                Text('${l.income} ${formatDong(income, locale: locale, sign: true)}',
                    style: TextStyle(color: c.thu, fontWeight: FontWeight.w700, fontFeatures: tabular)),
                Text('${l.expense} ${formatDong(-expense, locale: locale)}',
                    style: TextStyle(color: c.chi, fontWeight: FontWeight.w700, fontFeatures: tabular)),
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
                          Icon(searchingAll ? Icons.search_off : Icons.savings_outlined, size: 48, color: c.mute),
                          const SizedBox(height: 12),
                          Text(searchingAll || _kind != null || _categoryId != null ? l.noResults : l.emptyTitle,
                              style: Theme.of(context).textTheme.titleMedium),
                          if (!searchingAll) ...[
                            const SizedBox(height: 4),
                            Text(l.emptyBody, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      for (final d in groups.keys) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 14, bottom: 6),
                          child: Row(children: [
                            Expanded(
                              child: Text(dayTitle(locale, d, now: now),
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                            ),
                            Text(
                              () {
                                final net = groups[d]!
                                    .fold<int>(0, (a, t) => a + (t.kind == kindIncome ? t.amount : -t.amount));
                                return formatDong(net, locale: locale, sign: true);
                              }(),
                              style: TextStyle(color: c.mute, fontFeatures: tabular),
                            ),
                          ]),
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
                                    color: c.track,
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
                                        action: SnackBarAction(label: l.undo, onPressed: () => db.restore(t.id)),
                                      ));
                                  },
                                  child: InkWell(
                                    onTap: () => openEditTransaction(context, t),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: TransactionTile(tx: t, category: cats[t.categoryId]),
                                    ),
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
