import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../../ui/forms.dart';

/// Vay, cho vay theo người: trả dần, hạn trả, tổng phải thu/phải trả.
class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(loansProvider).value ?? const <LoanWithRemaining>[];
    final today = DateTime.now();
    String money(int v) => formatDong(v, locale: locale);
    final collect = items.where((x) => x.loan.lent && x.remaining > 0).fold<int>(0, (s, x) => s + x.remaining);
    final pay = items.where((x) => !x.loan.lent && x.remaining > 0).fold<int>(0, (s, x) => s + x.remaining);

    return Scaffold(
      appBar: AppBar(title: Text(l.loansTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.addLoan),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Row(children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.toCollect(money(collect)),
                        style: TextStyle(fontWeight: FontWeight.w800, color: c.thu, fontFeatures: tabular)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.toPay(money(pay)),
                        style: TextStyle(fontWeight: FontWeight.w800, color: c.chi, fontFeatures: tabular)),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Text(l.loansNote, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            if (items.isEmpty) EmptyHint(icon: Icons.swap_horiz, text: l.loansEmpty),
            for (final x in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Opacity(
                  opacity: x.remaining <= 0 ? 0.55 : 1,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Row(children: [
                          Expanded(
                            child: Text(x.loan.person, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          ),
                          Text(x.loan.lent ? l.lentLabel : l.borrowedLabel,
                              style: TextStyle(color: x.loan.lent ? c.thu : c.chi, fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 6),
                        Text(l.remainingOf(money(x.remaining), money(x.loan.amount)),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
                        const SizedBox(height: 6),
                        Meter(value: x.paidRatio, color: x.loan.lent ? c.thu : c.chi),
                        const SizedBox(height: 6),
                        Row(children: [
                          Expanded(
                            child: Text(
                              x.remaining <= 0
                                  ? l.paidTag
                                  : x.loan.dueDate == null
                                      ? '${fmtDate(x.loan.date)} · ${l.noDue}'
                                      : '${fmtDate(x.loan.date)} · ${x.loan.dueDate!.isBefore(today) ? l.overdue : l.dueOn(fmtDate(x.loan.dueDate!))}',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: x.remaining > 0 && (x.loan.dueDate?.isBefore(today) ?? false) ? c.chi : c.mute),
                            ),
                          ),
                          if (x.remaining > 0)
                            TextButton(
                              onPressed: () async {
                                final v = await askAmount(context, title: l.addPayment, initial: x.remaining);
                                if (v != null && v > 0) await ref.read(databaseProvider).addLoanPayment(x.loan.id, v);
                              },
                              child: Text(l.addPayment),
                            )
                          else
                            IconButton(
                              tooltip: l.delete,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ref.read(databaseProvider).deleteLoan(x.loan.id),
                            ),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _form(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    var lent = true;
    final person = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    var date = DateTime.now();
    DateTime? due;
    return showFormSheet(
      context,
      title: l.addLoan,
      canSave: () => person.text.trim().isNotEmpty && (parseAmount(amount.text) ?? 0) > 0,
      onSave: () => ref.read(databaseProvider).addLoan(
          person: person.text, lent: lent, amount: parseAmount(amount.text)!, date: date, dueDate: due, note: note.text),
      fields: (ctx, setState) => [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: true, label: Text(l.lentLabel)),
            ButtonSegment(value: false, label: Text(l.borrowedLabel)),
          ],
          selected: {lent},
          onSelectionChanged: (s) => setState(() => lent = s.first),
        ),
        TextField(
            controller: person,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.personLabel),
            onChanged: (_) => setState(() {})),
        MoneyField(controller: amount, label: l.amountLabel, onChanged: () => setState(() {})),
        DateField(label: l.dateLabel, value: date, onPicked: (d) => setState(() => date = d ?? date)),
        DateField(
            label: l.dueLabel, value: due, clearable: true, emptyLabel: l.noDue, onPicked: (d) => setState(() => due = d)),
        TextField(controller: note, decoration: InputDecoration(labelText: l.note)),
      ],
    );
  }
}
