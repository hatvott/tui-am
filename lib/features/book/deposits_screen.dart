import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/wealth.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/forms.dart';

/// Sổ tiết kiệm ngân hàng: đáo hạn, lãi dự kiến, tất toán.
class DepositsScreen extends ConsumerWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(depositsProvider).value ?? const <Deposit>[];
    final today = DateTime.now();
    String money(int v) => formatDong(v, locale: locale);

    return Scaffold(
      appBar: AppBar(title: Text(l.depositsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.addDeposit),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            if (items.isEmpty) EmptyHint(icon: Icons.account_balance_outlined, text: l.depositsEmpty),
            for (final d in items)
              Builder(builder: (context) {
                final end = depositMaturity(d.startDate, d.termMonths);
                final left = DateTime(end.year, end.month, end.day)
                    .difference(DateTime(today.year, today.month, today.day))
                    .inDays;
                final closed = d.closedAt != null;
                final soon = !closed && left <= 7;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Opacity(
                    opacity: closed ? 0.55 : 1,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(
                                child: Text(d.bank, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                            Text(money(d.principal),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontFeatures: tabular)),
                          ]),
                          const SizedBox(height: 4),
                          Text(
                            l.depositLine(d.ratePercent.toString().replaceAll('.', ','), '${d.termMonths}', fmtDate(d.startDate)),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            closed
                                ? l.closedTag
                                : '${l.maturityOn(fmtDate(end))}${left >= 0 ? ' · ${l.daysLeftCount(left)}' : ''}',
                            style: TextStyle(fontWeight: FontWeight.w700, color: soon ? c.chi : null),
                          ),
                          Text(l.interestAtMaturity(money(depositInterest(d.principal, d.ratePercent, d.termMonths))),
                              style: TextStyle(color: c.thu, fontWeight: FontWeight.w600)),
                          if (!closed)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => ref.read(databaseProvider).closeDeposit(d.id),
                                child: Text(l.closeDeposit),
                              ),
                            ),
                        ]),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Future<void> _form(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final bank = TextEditingController();
    final principal = TextEditingController();
    final rate = TextEditingController();
    final term = TextEditingController(text: '6');
    var start = DateTime.now();
    double? r() => double.tryParse(rate.text.replaceAll(',', '.'));
    int? t() => int.tryParse(term.text);
    return showFormSheet(
      context,
      title: l.addDeposit,
      canSave: () =>
          bank.text.trim().isNotEmpty && (parseAmount(principal.text) ?? 0) > 0 && (r() ?? -1) >= 0 && (t() ?? 0) > 0,
      onSave: () => ref.read(databaseProvider).addDeposit(
          bank: bank.text, principal: parseAmount(principal.text)!, ratePercent: r()!, termMonths: t()!, startDate: start),
      fields: (ctx, setState) => [
        TextField(controller: bank, decoration: InputDecoration(labelText: l.bankLabel), onChanged: (_) => setState(() {})),
        MoneyField(controller: principal, label: l.principalLabel, onChanged: () => setState(() {})),
        Row(children: [
          Expanded(
            child: TextField(
              controller: rate,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.rateLabel),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: term,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.termLabel),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ]),
        DateField(label: l.startLabel, value: start, onPicked: (d) => setState(() => start = d ?? start)),
      ],
    );
  }
}
