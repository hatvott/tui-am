import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import 'ios_auto_screen.dart';

/// Chờ xác nhận: dán tin ngân hàng -> app bóc số tiền, chiều, thời điểm, gợi ý danh mục -> người dùng Ghi hoặc Bỏ.
class PendingScreen extends ConsumerStatefulWidget {
  const PendingScreen({super.key, this.autoPaste = false});

  /// Mở màn là đọc luôn bộ nhớ tạm (từ nút "Dán tin ngân hàng").
  final bool autoPaste;

  @override
  ConsumerState<PendingScreen> createState() => _PendingScreenState();
}

class _PendingScreenState extends ConsumerState<PendingScreen> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.autoPaste) WidgetsBinding.instance.addPostFrameCallback((_) => _pasteClipboard());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _undoSnack(String text, VoidCallback onUndo) {
    final l = AppL10n.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: l.undo, onPressed: onUndo),
      ));
  }

  Future<void> _confirm(Pending p) async {
    final db = ref.read(databaseProvider);
    final txId = await db.confirmPending(p.id);
    if (mounted) _undoSnack(AppL10n.of(context).confirm, () => db.restorePending(p, txId: txId));
  }

  Future<void> _dismiss(Pending p) async {
    final db = ref.read(databaseProvider);
    await db.dismissPending(p.id);
    if (mounted) _undoSnack(AppL10n.of(context).dismiss, () => db.restorePending(p));
  }

  Future<void> _confirmAll(List<Pending> items) async {
    final db = ref.read(databaseProvider);
    final done = <(Pending, String)>[];
    for (final p in items) {
      done.add((p, await db.confirmPending(p.id)));
    }
    if (!mounted) return;
    _undoSnack(AppL10n.of(context).confirmAll, () async {
      for (final (p, id) in done) {
        await db.restorePending(p, txId: id);
      }
    });
  }

  void _snack(String s) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(s)));

  Future<void> _read(String text) async {
    if (text.trim().isEmpty) return;
    final l = AppL10n.of(context);
    final r = await ref.read(databaseProvider).addPendingsFromText(text);
    if (!mounted) return;
    _text.clear();
    _snack(
      r.similar > 0
          ? '${l.pasteResult(r.added, r.duplicate + r.rejected)}\n${l.pasteSimilar(r.similar)}'
          : l.pasteResult(r.added, r.duplicate + r.rejected),
    );
  }

  Future<void> _pasteClipboard() async {
    final l = AppL10n.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final s = data?.text ?? '';
    if (s.trim().isEmpty) {
      _snack(l.clipboardEmpty);
      return;
    }
    await _read(s);
  }

  Future<void> _pickCategory(Pending p, List<Category> cats) async {
    final l = AppL10n.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in cats.where((c) => c.kind == p.kind && !c.hidden))
              ListTile(
                leading: Icon(categoryIcon(c)),
                title: Text(categoryName(l, c)),
                selected: c.id == p.categoryId,
                onTap: () => Navigator.pop(ctx, c.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) await ref.read(databaseProvider).updatePending(p.id, categoryId: picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(pendingsProvider).value ?? const <Pending>[];
    final cats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final byId = {for (final x in cats) x.id: x};

    return Scaffold(
      appBar: AppBar(title: Text(l.pendingTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FilledButton.icon(
              onPressed: _pasteClipboard,
              icon: const Icon(Icons.content_paste),
              label: Text(l.pasteFromClipboard),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(hintText: l.pasteHint),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => _read(_text.text), child: Text(l.readMessages)),
            ),
            if (!kIsWeb && Platform.isIOS)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const IosAutoScreen())),
                  icon: const Icon(Icons.bolt_outlined),
                  label: Text(l.iosAutoTitle),
                ),
              ),
            Row(children: [
              Icon(Icons.lock_outline, size: 16, color: c.mute),
              const SizedBox(width: 6),
              Expanded(child: Text(l.pendingPrivacy, style: Theme.of(context).textTheme.bodySmall)),
            ]),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.pendingEmpty, textAlign: TextAlign.center, style: TextStyle(color: c.mute)),
              )
            else ...[
              Row(children: [
                Expanded(child: Text(l.pendingBanner(items.length), style: Theme.of(context).textTheme.titleMedium)),
                TextButton(
                  onPressed: () => _confirmAll(items),
                  child: Text(l.confirmAll),
                ),
              ]),
              const SizedBox(height: 8),
              for (final p in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(
                                p.note.isEmpty ? '—' : p.note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatDong(p.kind == kindIncome ? p.amount : -p.amount, locale: locale, sign: true),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: tabular,
                                  color: p.kind == kindIncome ? c.thu : c.chi),
                            ),
                          ]),
                          const SizedBox(height: 2),
                          Text(
                            '${dayTitle(locale, p.occurredAt)} · ${p.occurredAt.hour.toString().padLeft(2, '0')}:${p.occurredAt.minute.toString().padLeft(2, '0')}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          Row(children: [
                            if (byId[p.categoryId] case final cat?)
                              ActionChip(
                                avatar: Icon(categoryIcon(cat), size: 18),
                                label: Text(categoryName(l, cat)),
                                onPressed: () => _pickCategory(p, cats),
                              ),
                            const Spacer(),
                            TextButton(onPressed: () => _dismiss(p), child: Text(l.dismiss)),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
                              onPressed: () => _confirm(p),
                              child: Text(l.confirm),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
