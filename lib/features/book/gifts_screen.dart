import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/search.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/forms.dart';

String eventLabel(AppL10n l, String e) => switch (e) {
      'wedding' => l.eventWedding,
      'funeral' => l.eventFuneral,
      'newborn' => l.eventNewborn,
      'housewarming' => l.eventHousewarming,
      'birthday' => l.eventBirthday,
      _ => l.eventOther,
    };

const _events = ['wedding', 'funeral', 'newborn', 'housewarming', 'birthday', 'other'];

/// Sổ hiếu hỷ: đi và nhận theo người; khi ghi khoản đi, nhắc lần trước người đó mừng mình bao nhiêu.
class GiftsScreen extends ConsumerStatefulWidget {
  const GiftsScreen({super.key});

  @override
  ConsumerState<GiftsScreen> createState() => _GiftsScreenState();
}

class _GiftsScreenState extends ConsumerState<GiftsScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final all = ref.watch(giftsProvider).value ?? const <Gift>[];
    final items = _q.trim().isEmpty ? all : all.where((g) => foldVi(g.person).contains(foldVi(_q))).toList();
    final received = all.where((g) => !g.given).length;

    return Scaffold(
      appBar: AppBar(title: Text(l.giftsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showGiftForm(context, ref, person: _q.trim()),
        icon: const Icon(Icons.add),
        label: Text(l.addGift),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Text(l.giftsSummary(received, all.length - received), style: TextStyle(color: c.mute)),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchByName, isDense: true),
              onChanged: (v) => setState(() => _q = v),
            ),
            const SizedBox(height: 12),
            if (all.isEmpty) EmptyHint(icon: Icons.card_giftcard_outlined, text: l.giftsEmpty),
            if (items.isNotEmpty)
              Card(
                child: Column(children: [
                  for (final g in items)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (g.given ? c.chi : c.thu).withValues(alpha: 0.16),
                        foregroundColor: g.given ? c.chi : c.thu,
                        child: Icon(g.given ? Icons.north_east : Icons.south_west),
                      ),
                      title: Text(g.person, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${eventLabel(l, g.event)} · ${fmtDate(g.date)}${g.note.isEmpty ? '' : ' · ${g.note}'}'),
                      trailing: Text(
                        formatDong(g.given ? -g.amount : g.amount, locale: locale, sign: true),
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontFeatures: tabular, color: g.given ? c.chi : c.thu),
                      ),
                      onTap: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text('${g.person} · ${eventLabel(l, g.event)}'),
                            content: Text(formatDong(g.amount, locale: locale)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
                              FilledButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.close)),
                            ],
                          ),
                        );
                        if (ok == true) await ref.read(databaseProvider).deleteGift(g.id);
                      },
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> showGiftForm(BuildContext context, WidgetRef ref, {String person = ''}) {
  final l = AppL10n.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  final db = ref.read(databaseProvider);
  var given = true;
  var event = 'wedding';
  var also = true;
  var date = DateTime.now();
  final name = TextEditingController(text: person);
  final amount = TextEditingController();
  final note = TextEditingController();
  Gift? last;
  var lookedUp = '';
  return showFormSheet(
    context,
    title: l.addGift,
    canSave: () => name.text.trim().isNotEmpty && (parseAmount(amount.text) ?? 0) > 0,
    onSave: () => db.addGift(
      person: name.text,
      event: event,
      given: given,
      amount: parseAmount(amount.text)!,
      date: date,
      note: note.text,
      alsoTransaction: also,
      transactionNote: '${eventLabel(l, event)} · ${name.text.trim()}',
    ),
    fields: (ctx, setState) {
      // Tra "lần trước họ mừng mình" khi tên đổi.
      if (name.text.trim() != lookedUp) {
        lookedUp = name.text.trim();
        db.lastGiftFrom(lookedUp).then((g) {
          if (ctx.mounted) setState(() => last = g);
        });
      }
      return [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: true, label: Text(l.giftGiven)),
            ButtonSegment(value: false, label: Text(l.giftReceived)),
          ],
          selected: {given},
          onSelectionChanged: (s) => setState(() => given = s.first),
        ),
        TextField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l.personLabel),
          onChanged: (_) => setState(() {}),
        ),
        if (given && last != null)
          Text(
            l.lastTimeFrom(last!.person, formatDong(last!.amount, locale: locale), fmtDate(last!.date)),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in _events)
            ChoiceChip(
              showCheckmark: false,
              selected: event == e,
              label: Text(eventLabel(l, e)),
              onSelected: (_) => setState(() => event = e),
            ),
        ]),
        MoneyField(controller: amount, label: l.amountLabel, onChanged: () => setState(() {})),
        DateField(label: l.dateLabel, value: date, onPicked: (d) => setState(() => date = d ?? date)),
        TextField(controller: note, decoration: InputDecoration(labelText: l.note)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.alsoRecord),
          value: also,
          onChanged: (v) => setState(() => also = v),
        ),
      ];
    },
  );
}
