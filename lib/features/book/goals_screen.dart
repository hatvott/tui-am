import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/wealth.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../../ui/forms.dart';

/// Mục tiêu tiết kiệm và quỹ khẩn cấp (đủ mấy tháng chi).
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(goalsProvider).value ?? const <Goal>[];
    final avg = ref.watch(avgExpenseProvider).value ?? 0;
    String money(int v) => formatDong(v, locale: locale);
    final db = ref.read(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.goalsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context, ref, suggestEmergency: !items.any((g) => g.emergency), avg: avg),
        icon: const Icon(Icons.add),
        label: Text(l.addGoal),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            if (avg > 0) ...[
              Text(l.emergencyHint(money(avg)), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
            ],
            if (items.isEmpty) EmptyHint(icon: Icons.savings_outlined, text: l.goalsEmpty),
            for (final g in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                g.emergency ? '${l.emergencyFund} · ${g.name}' : g.name,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              g.emergency && emergencyMonths(g.saved, avg) != null
                                  ? l.emergencyMonths(
                                      emergencyMonths(g.saved, avg)!.toString().replaceAll('.', ','),
                                    )
                                  : l.goalProgress(
                                      formatDong(g.saved, locale: locale).replaceAll('đ', ''),
                                      money(g.target),
                                    ),
                              style: TextStyle(color: c.mute, fontFeatures: tabular),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Meter(
                          value: g.emergency && emergencyMonths(g.saved, avg) != null
                              ? emergencyMonths(g.saved, avg)! / 6
                              : g.saved / g.target,
                          color: g.emergency ? c.thu : null,
                          height: 12,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                money(g.saved),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontFeatures: tabular),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                final v = await askAmount(context, title: l.withdraw);
                                if (v != null && v > 0) await db.addToGoal(g.id, -v);
                              },
                              child: Text(l.withdraw),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                              onPressed: () async {
                                final v = await askAmount(context, title: l.addMoney);
                                if (v != null && v > 0) await db.addToGoal(g.id, v);
                              },
                              child: Text(l.addMoney),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _form(
    BuildContext context,
    WidgetRef ref, {
    required bool suggestEmergency,
    required int avg,
  }) {
    final l = AppL10n.of(context);
    var emergency = suggestEmergency;
    final name = TextEditingController(text: suggestEmergency ? l.emergencyFund : '');
    final target = TextEditingController(text: suggestEmergency && avg > 0 ? '${avg * 6}' : '');
    final saved = TextEditingController();
    return showFormSheet(
      context,
      title: l.addGoal,
      canSave: () => name.text.trim().isNotEmpty && (parseAmount(target.text) ?? 0) > 0,
      onSave: () => ref
          .read(databaseProvider)
          .addGoal(
            name: name.text,
            target: parseAmount(target.text)!,
            saved: parseAmount(saved.text) ?? 0,
            emergency: emergency,
          ),
      fields: (ctx, setState) => [
        TextField(
          controller: name,
          decoration: InputDecoration(labelText: l.goalName),
          onChanged: (_) => setState(() {}),
        ),
        MoneyField(controller: target, label: l.goalTarget, onChanged: () => setState(() {})),
        MoneyField(controller: saved, label: l.goalSaved, onChanged: () => setState(() {})),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.setAsEmergency),
          value: emergency,
          onChanged: (v) => setState(() => emergency = v),
        ),
      ],
    );
  }
}
