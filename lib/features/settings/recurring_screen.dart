import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Danh sách khoản định kỳ; thêm bằng một bảng nhập gọn, xoá bằng nút thùng rác.
class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(recurringsProvider).value ?? const <Recurring>[];
    final cats = {for (final c in ref.watch(categoriesProvider).value ?? const <Category>[]) c.id: c};
    return Scaffold(
      appBar: AppBar(title: Text(l.recurring)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.recurringAdd),
      ),
      body: SafeArea(
        child: items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l.recurringEmpty, textAlign: TextAlign.center),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final r in items)
                    if (cats[r.categoryId] case final cat?)
                      ListTile(
                        leading: Icon(categoryIcon(cat)),
                        title: Text(r.note.isEmpty ? categoryName(l, cat) : r.note),
                        subtitle: Text(l.recurringEveryMonth(r.dayOfMonth)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(formatDong(r.amount, locale: locale, sign: false),
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          IconButton(
                            tooltip: l.recurringDelete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref.read(databaseProvider).deleteRecurring(r.id),
                          ),
                        ]),
                      ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.recurringDeleteNote, style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l = AppL10n.of(context);
    final cats = ref.read(categoriesProvider).value ?? const <Category>[];
    final amountCtl = TextEditingController();
    final noteCtl = TextEditingController();
    var kind = kindExpense;
    var day = DateTime.now().day;
    String? catId;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        final list = cats.where((c) => c.kind == kind).toList();
        catId ??= list.first.id;
        if (!list.any((c) => c.id == catId)) catId = list.first.id;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, children: [
                ChoiceChip(
                    label: Text(l.expense),
                    selected: kind == kindExpense,
                    onSelected: (_) => setS(() => kind = kindExpense)),
                ChoiceChip(
                    label: Text(l.income),
                    selected: kind == kindIncome,
                    onSelected: (_) => setS(() => kind = kindIncome)),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.recurringAmount),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: catId,
                items: [for (final c in list) DropdownMenuItem(value: c.id, child: Text(categoryName(l, c)))],
                onChanged: (v) => setS(() => catId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: day,
                decoration: InputDecoration(labelText: l.recurringDay),
                items: [for (var i = 1; i <= 31; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                onChanged: (v) => setS(() => day = v ?? day),
              ),
              const SizedBox(height: 12),
              TextField(controller: noteCtl, decoration: InputDecoration(labelText: l.recurringNote)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final amount = parseAmount(amountCtl.text) ?? 0;
                  if (amount <= 0) return;
                  final db = ref.read(databaseProvider);
                  await db.addRecurring(
                      amount: amount, kind: kind, categoryId: catId!, dayOfMonth: day, note: noteCtl.text);
                  await db.generateDueRecurrings();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(l.recurringSave),
              ),
            ]),
          ),
        );
      }),
    );
  }
}
