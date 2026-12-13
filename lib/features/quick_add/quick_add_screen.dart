import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Nhập nhanh: số tiền + Lưu là đủ. Danh mục mặc định là loại dùng gần nhất, ngày mặc định hôm nay.
class QuickAddScreen extends ConsumerStatefulWidget {
  const QuickAddScreen({super.key});

  @override
  ConsumerState<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends ConsumerState<QuickAddScreen> {
  int _kind = kindExpense;
  String _digits = '';
  String? _categoryId;
  bool _categoryTouched = false;
  DateTime _date = _today();
  final _text = TextEditingController();
  bool _saving = false;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    _loadDefaultCategory();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _loadDefaultCategory() async {
    final db = ref.read(databaseProvider);
    final last = await db.lastCategoryId(_kind);
    if (!mounted || _categoryTouched) return;
    setState(() => _categoryId = last ?? (_kind == kindExpense ? 'seed_other' : 'seed_otherIn'));
  }

  void _setKind(int kind) {
    if (kind == _kind) return;
    setState(() {
      _kind = kind;
      _categoryId = null;
      _categoryTouched = false;
    });
    _loadDefaultCategory();
  }

  void _onText(String value) {
    final q = parseQuickText(value);
    if (q.amount != null) setState(() => _digits = q.amount.toString());
  }

  Future<void> _save() async {
    final amount = digitsToAmount(_digits);
    if (amount <= 0 || _saving) return;
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final note = parseQuickText(_text.text).note;
    final now = DateTime.now();
    final id = await db.addTransaction(
      amount: amount,
      kind: _kind,
      categoryId: _categoryId ?? (_kind == kindExpense ? 'seed_other' : 'seed_otherIn'),
      note: note,
      // giữ giờ hiện tại nếu là hôm nay để sắp xếp đúng thứ tự
      occurredAt: _date == _today() ? now : _date.add(const Duration(hours: 12)),
      now: now,
    );
    nav.pop();
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(l.saved),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: l.undo, onPressed: () => db.softDelete(id)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    final amount = digitsToAmount(_digits);
    final kindColor = _kind == kindIncome ? c.thu : c.chi;
    final cats = (ref.watch(categoriesProvider).value ?? const <Category>[])
        .where((x) => x.kind == _kind)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.close,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l.addTransaction),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: kindExpense, label: Text('− ${l.expense}')),
                      ButtonSegment(value: kindIncome, label: Text('+ ${l.income}')),
                    ],
                    selected: {_kind},
                    onSelectionChanged: (s) => _setKind(s.first),
                    style: SegmentedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      selectedBackgroundColor: kindColor,
                      selectedForegroundColor: Colors.white,
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      side: BorderSide(color: c.edge, width: 1.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(width: kMinTap),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formatDong(amount, locale: locale),
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                fontFeatures: tabular,
                                color: amount == 0 ? c.mute : kindColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l.backspace,
                        constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
                        icon: const Icon(Icons.backspace_outlined),
                        onPressed: () => setState(() => _digits = backspaceDigits(_digits)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _text,
                    onChanged: _onText,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l.quickTextLabel,
                      hintText: l.quickTextHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in cats)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: _categoryId == cat.id,
                              showCheckmark: false,
                              avatar: Icon(categoryIcon(cat), size: 18),
                              label: Text(categoryName(l, cat)),
                              onSelected: (_) => setState(() {
                                _categoryId = cat.id;
                                _categoryTouched = true;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        selected: _date == _today(),
                        showCheckmark: false,
                        label: Text(l.today),
                        onSelected: (_) => setState(() => _date = _today()),
                      ),
                      ChoiceChip(
                        selected: _date == _today().subtract(const Duration(days: 1)),
                        showCheckmark: false,
                        label: Text(l.yesterday),
                        onSelected: (_) =>
                            setState(() => _date = _today().subtract(const Duration(days: 1))),
                      ),
                      IconButton(
                        tooltip: l.pickDate,
                        constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
                        icon: const Icon(Icons.calendar_today_outlined),
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(2000),
                            lastDate: _today(),
                          );
                          if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _MoneyPad(
              onInput: (s) => setState(() => _digits = appendDigits(_digits, s)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: amount > 0
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: kindColor,
                          foregroundColor: Colors.white,
                          side: BorderSide.none,
                        ),
                        onPressed: _saving ? null : _save,
                        child: Text(l.save))
                    : OutlinedButton(
                        onPressed: null,
                        child: Text(l.saveNeedAmount),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bàn phím tiền Việt: 1–9, 00, 0, 000 và xoá lùi.
class _MoneyPad extends StatelessWidget {
  const _MoneyPad({required this.onInput});
  final void Function(String) onInput;

  @override
  Widget build(BuildContext context) {
    Widget key(String s) => Expanded(child: _PadKey(label: s, onTap: () => onInput(s)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(children: [key('1'), key('2'), key('3')]),
          Row(children: [key('4'), key('5'), key('6')]),
          Row(children: [key('7'), key('8'), key('9')]),
          Row(children: [key('00'), key('0'), key('000')]),
        ],
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Center(
                child: Text(label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
