import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/note_suggest.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../categories/categories_screen.dart';
import '../pending/pending_screen.dart';

/// Mở màn sửa một giao dịch.
void openEditTransaction(BuildContext context, Transaction tx) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => QuickAddScreen(editing: tx),
  ));
}

/// Mẫu gợi ý cho người mới (chưa có lịch sử). Ghi chú: giả định giá phổ biến, người dùng sửa được ngay.
List<QuickTemplate> _starterTemplates(String locale) {
  final vi = locale.startsWith('vi');
  return [
    QuickTemplate(note: vi ? 'Cà phê' : 'Coffee', amount: 25000, kind: kindExpense, categoryId: 'seed_food'),
    QuickTemplate(note: vi ? 'Ăn sáng' : 'Breakfast', amount: 30000, kind: kindExpense, categoryId: 'seed_food'),
    QuickTemplate(note: vi ? 'Xăng' : 'Fuel', amount: 80000, kind: kindExpense, categoryId: 'seed_transport'),
    QuickTemplate(note: vi ? 'Đi chợ' : 'Groceries', amount: 200000, kind: kindExpense, categoryId: 'seed_market'),
  ];
}

String _shortMoney(int v, String locale) {
  if (v % 1000000 == 0 && v >= 1000000) return '${v ~/ 1000000}tr';
  if (v % 1000 == 0) return '${v ~/ 1000}k';
  return formatDong(v, locale: locale);
}

/// Nhập nhanh: số tiền + Lưu là đủ (3 chạm), mẫu nhanh 2 chạm. Cũng dùng để sửa khoản đã ghi.
class QuickAddScreen extends ConsumerStatefulWidget {
  const QuickAddScreen({super.key, this.editing});
  final Transaction? editing;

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

  List<NoteHistoryItem> _history = const [];

  Future<void> _loadHistory() async {
    final kind = _kind;
    final h = await ref.read(databaseProvider).recentNoteHistory(kind);
    if (mounted && kind == _kind) setState(() => _history = h);
  }

  bool get _isEdit => widget.editing != null;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    // Thông báo "Đã lưu" của lần trước nổi ở đáy, che nút Lưu: ẩn khi mở màn nhập.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    });
    final e = widget.editing;
    if (e != null) {
      _kind = e.kind;
      _digits = e.amount.toString();
      _categoryId = e.categoryId;
      _categoryTouched = true;
      _date = DateTime(e.occurredAt.year, e.occurredAt.month, e.occurredAt.day);
      _text.text = e.note;
    } else {
      _loadDefaultCategory();
    }
    _loadHistory();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _fallback(int kind) => kind == kindExpense ? 'seed_other' : 'seed_otherIn';

  Future<void> _loadDefaultCategory() async {
    final db = ref.read(databaseProvider);
    final last = await db.lastCategoryId(_kind);
    if (!mounted || _categoryTouched) return;
    setState(() => _categoryId = last ?? _fallback(_kind));
  }

  void _setKind(int kind) {
    if (kind == _kind) return;
    setState(() {
      _kind = kind;
      _categoryId = null;
      _categoryTouched = false;
    });
    _loadDefaultCategory();
    _loadHistory();
  }

  void _onText(String value) {
    final q = parseQuickText(value);
    if (q.amount != null) setState(() => _digits = q.amount.toString());
    _suggestFromNote(q.amount != null ? q.note : value);
  }

  /// Chưa chọn danh mục bằng tay thì đoán từ ghi chú (đã học + từ khoá).
  Future<void> _suggestFromNote(String note) async {
    if (_categoryTouched || note.trim().length < 2) return;
    final kind = _kind;
    final id = await ref.read(databaseProvider).suggestCategoryId(note, kind);
    if (!mounted || _categoryTouched || kind != _kind) return;
    if (id == 'seed_other' || id == 'seed_otherIn') return;
    setState(() => _categoryId = id);
  }

  void _pickCategory(String id) => setState(() {
        _categoryId = id;
        _categoryTouched = true;
      });

  void _applyTemplate(QuickTemplate t) => setState(() {
        _kind = t.kind;
        _digits = t.amount.toString();
        _categoryId = t.categoryId;
        _categoryTouched = true;
        _text.text = t.note;
      });

  Future<void> _save() async {
    final amount = digitsToAmount(_digits);
    if (amount <= 0 || _saving) return;
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final q = parseQuickText(_text.text);
    final note = q.amount != null ? q.note : _text.text.trim();
    final now = DateTime.now();
    final catId = _categoryId ?? _fallback(_kind);
    final e = widget.editing;
    if (e != null) {
      final sameDay = DateTime(e.occurredAt.year, e.occurredAt.month, e.occurredAt.day) == _date;
      await db.updateTransaction(e.id,
          amount: amount,
          kind: _kind,
          categoryId: catId,
          note: note,
          occurredAt: sameDay ? e.occurredAt : _date.add(const Duration(hours: 12)),
          now: now);
      nav.pop();
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l.saved), duration: const Duration(seconds: 3)));
      return;
    }
    final nudge = _kind == kindExpense ? _budgetNudge(l, catId, amount) : null;
    final id = await db.addTransaction(
      amount: amount,
      kind: _kind,
      categoryId: catId,
      note: note,
      // giữ giờ hiện tại nếu là hôm nay để sắp xếp đúng thứ tự
      occurredAt: _date == _today() ? now : _date.add(const Duration(hours: 12)),
      now: now,
    );
    nav.pop();
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(nudge ?? l.saved),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: l.undo, onPressed: () => db.softDelete(id)),
      ));
  }

  /// Nhắc nhẹ khi khoản này làm nhóm (hoặc tổng) vượt mốc 80% hay 100% hạn mức tháng.
  String? _budgetNudge(AppL10n l, String catId, int amount) {
    final budgets = ref.read(budgetsProvider).value ?? const <String, int>{};
    if (budgets.isEmpty) return null;
    final month = ref.read(thisMonthProvider);
    final totals = ref.read(categoryTotalsForProvider(month)).value ?? const <CategoryTotal>[];
    final spentCat = totals.where((t) => t.categoryId == catId).fold<int>(0, (a, b) => a + b.total);
    final spentAll = totals.fold<int>(0, (a, b) => a + b.total);
    int? crossed(int spent, int? limit) {
      if (limit == null || limit <= 0) return null;
      final before = spent / limit, after = (spent + amount) / limit;
      for (final mark in [1.0, 0.8]) {
        if (before < mark && after >= mark) return (after * 100).round();
      }
      return null;
    }
    final cat = ref.read(categoriesProvider).value?.where((c) => c.id == catId).firstOrNull;
    final pc = crossed(spentCat, budgets[catId]);
    if (pc != null && cat != null) return l.budgetNudge(categoryName(l, cat), pc);
    final pt = crossed(spentAll, budgets[totalBudgetKey]);
    if (pt != null) return l.budgetNudge(l.thisMonth, pt);
    return null;
  }

  Future<void> _delete() async {
    final e = widget.editing!;
    final db = ref.read(databaseProvider);
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    await db.softDelete(e.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(l.deleted),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: l.undo, onPressed: () => db.restore(e.id)),
      ));
  }

  Future<void> _pickDate() async {
    final l = AppL10n.of(context);
    final today = _today();
    final choice = await showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.today_outlined), title: Text(l.today), onTap: () => Navigator.pop(ctx, today)),
            ListTile(
                leading: const Icon(Icons.history),
                title: Text(l.yesterday),
                onTap: () => Navigator.pop(ctx, today.subtract(const Duration(days: 1)))),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(l.pickDate),
              onTap: () async {
                final d = await showDatePicker(
                    context: ctx, initialDate: _date, firstDate: DateTime(2000), lastDate: today);
                if (ctx.mounted) Navigator.pop(ctx, d);
              },
            ),
          ],
        ),
      ),
    );
    if (choice != null) setState(() => _date = DateTime(choice.year, choice.month, choice.day));
  }

  Future<void> _openAllCategories(List<Category> cats) async {
    final l = AppL10n.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.allCategories, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 8),
              Flexible(
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 4,
                  childAspectRatio: MediaQuery.textScalerOf(ctx).scale(13) > 15 ? 0.7 : 0.95,
                  children: [
                    for (final cat in cats)
                      _CatCell(
                        icon: categoryIcon(cat),
                        label: categoryName(l, cat),
                        selected: cat.id == _categoryId,
                        onTap: () => Navigator.pop(ctx, cat.id),
                      ),
                    _CatCell(
                      icon: Icons.add,
                      label: l.newCategory,
                      selected: false,
                      onTap: () async {
                        final id = await showCategoryEditor(ctx, ref, kind: _kind);
                        if (ctx.mounted && id != null) Navigator.pop(ctx, id);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) _pickCategory(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    final amount = digitsToAmount(_digits);
    final kindColor = _kind == kindIncome ? c.thu : c.chi;
    final onKind = Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2B1E17) : Colors.white;
    final allCats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final cats = allCats.where((x) => x.kind == _kind && (!x.hidden || x.id == _categoryId)).toList();
    final catById = {for (final x in allCats) x.id: x};

    // Lưới 4x2: 7 danh mục + "Thêm"; danh mục đang chọn luôn hiện.
    var grid = cats.take(7).toList();
    if (_categoryId != null && !grid.any((x) => x.id == _categoryId) && catById[_categoryId] != null) {
      grid = [...grid.take(6), catById[_categoryId]!];
    }

    // Mẫu nhanh: từ lịch sử, thêm gợi ý khởi đầu nếu còn chỗ.
    final history = (ref.watch(templatesProvider).value ?? const <QuickTemplate>[]);
    final templates = <QuickTemplate>[
      ...history.where((t) => t.kind == _kind),
      if (_kind == kindExpense && !_isEdit)
        ..._starterTemplates(locale).where((s) => !history.any((h) => h.note.toLowerCase() == s.note.toLowerCase())),
    ].where((t) => catById.containsKey(t.categoryId)).take(8).toList();

    // Ngân sách nhóm đang chọn: còn bao nhiêu sau khoản này.
    String? budgetHint;
    var budgetWarn = false;
    final budgets = ref.watch(budgetsProvider).value ?? const <String, int>{};
    if (_kind == kindExpense && _categoryId != null && budgets[_categoryId] != null) {
      final month = ref.watch(thisMonthProvider);
      final spent = (ref.watch(categoryTotalsForProvider(month)).value ?? const <CategoryTotal>[])
          .where((t) => t.categoryId == _categoryId)
          .fold<int>(0, (a, b) => a + b.total);
      final left = budgets[_categoryId]! - spent - (_isEdit ? 0 : amount);
      final name = categoryName(l, catById[_categoryId]!);
      budgetWarn = left < budgets[_categoryId]! * 0.2;
      budgetHint = left >= 0
          ? l.categoryLeft(name, formatDong(left, locale: locale))
          : l.categoryOver(name, formatDong(-left, locale: locale));
    }

    final today = _today();
    final dateLabel = _date == today
        ? l.today
        : _date == today.subtract(const Duration(days: 1))
            ? l.yesterday
            : '${_date.day}/${_date.month}${_date.year == today.year ? '' : '/${_date.year}'}';

    return PopScope(
      // Đang gõ dở số tiền: hỏi trước khi bỏ, cả nút X lẫn cử chỉ back (rà soát UX T3).
      canPop: _isEdit || _digits.isEmpty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l.discardTitle),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.discardKeep)),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.discardYes)),
            ],
          ),
        );
        if (ok == true) nav.pop();
      },
      child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.close,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        centerTitle: true,
        title: Text(_isEdit ? l.editTransaction : l.addTransaction),
        actions: [
          if (!_isEdit)
            IconButton(
              tooltip: l.pasteBank,
              icon: const Icon(Icons.content_paste),
              onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                  builder: (_) => const PendingScreen(autoPaste: true))),
            ),
          if (_isEdit)
            IconButton(tooltip: l.delete, icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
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
                      selectedForegroundColor: onKind,
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      side: BorderSide(color: c.edge, width: 1.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Semantics(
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
                  if (budgetHint != null)
                    Text(budgetHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: budgetWarn ? c.chi : c.mute, fontWeight: budgetWarn ? FontWeight.w700 : null)),
                  if (templates.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(l.templates, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(48),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: templates.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final t = templates[i];
                          return ActionChip(
                            backgroundColor: c.track,
                            side: BorderSide.none,
                            label: Text('${t.note} ${_shortMoney(t.amount, locale)}'),
                            onPressed: () => _applyTemplate(t),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    childAspectRatio: MediaQuery.textScalerOf(context).scale(16) > 20 ? 0.8 : 1.0,
                    children: [
                      for (final cat in grid)
                        _CatCell(
                          icon: categoryIcon(cat),
                          label: categoryName(l, cat),
                          selected: cat.id == _categoryId,
                          onTap: () => _pickCategory(cat.id),
                        ),
                      _CatCell(icon: Icons.more_horiz, label: l.more, selected: false, onTap: () => _openAllCategories(cats)),
                    ],
                  ),
                  if (_text.text.trim().isEmpty)
                    Builder(builder: (_) {
                      final sugs = suggestNotes(
                        _history,
                        amount: int.tryParse(_digits),
                        categoryId: _categoryTouched ? _categoryId : null,
                        now: DateTime.now(),
                      );
                      if (sugs.isEmpty) return const SizedBox.shrink();
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            for (final n in sugs)
                              ActionChip(
                                key: ValueKey('note_sug_$n'),
                                label: Text(n),
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  setState(() => _text.text = n);
                                  _suggestFromNote(n);
                                },
                              ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.event_outlined, size: 18),
                        label: Text(dateLabel),
                        tooltip: l.pickDate,
                        onPressed: _pickDate,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _text,
                          onChanged: _onText,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: l.noteHint,
                            prefixIcon: const Icon(Icons.edit_note),
                            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Bàn phím chữ đang mở: ẩn bàn phím số để ô ghi chú không bị che (máy thấp).
            if (MediaQuery.viewInsetsOf(context).bottom == 0) _MoneyPad(
              onInput: (s) => setState(() => _digits = appendDigits(_digits, s)),
              onBackspace: () => setState(() => _digits = backspaceDigits(_digits)),
              backspaceLabel: l.backspace,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: amount > 0
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: kindColor,
                          foregroundColor: onKind,
                          side: BorderSide.none,
                        ),
                        onPressed: _saving ? null : _save,
                        child: Text(_isEdit ? l.saveChanges : (_kind == kindIncome ? l.saveIncome : l.saveExpense)))
                    : OutlinedButton(
                        onPressed: null,
                        child: Text(l.saveNeedAmount),
                      ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _CatCell extends StatelessWidget {
  const _CatCell({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: selected ? scheme.surfaceContainerHighest : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: selected ? BorderSide(color: scheme.onSurface, width: 2) : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: c.track,
                  foregroundColor: scheme.onSurface,
                  child: Icon(icon, size: 22),
                ),
                const SizedBox(height: 4),
                Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bàn phím tiền Việt: 1–9, 000, 0 và xoá lùi.
class _MoneyPad extends StatelessWidget {
  const _MoneyPad({required this.onInput, required this.onBackspace, required this.backspaceLabel});
  final void Function(String) onInput;
  final VoidCallback onBackspace;
  final String backspaceLabel;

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
          Row(children: [
            key('000'),
            key('0'),
            Expanded(
              child: _PadKey(label: backspaceLabel, icon: Icons.backspace_outlined, onTap: onBackspace),
            ),
          ]),
        ],
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({required this.label, required this.onTap, this.icon});
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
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
                child: icon != null
                    ? Icon(icon, size: 26)
                    : Text(label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
