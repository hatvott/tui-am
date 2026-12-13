import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/labels.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Thêm hoặc sửa danh mục: tên + biểu tượng. Trả id danh mục (null nếu huỷ).
Future<String?> showCategoryEditor(BuildContext context, WidgetRef ref, {Category? cat, int kind = kindExpense}) {
  final l = AppL10n.of(context);
  final name = TextEditingController(text: cat == null ? '' : categoryName(l, cat));
  var icon = cat?.icon ?? cat?.code ?? 'other';
  if (!kCategoryIcons.containsKey(icon)) icon = 'other';
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(cat == null ? l.newCategory : l.editCategory),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: name,
                autofocus: cat == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.categoryNameLabel),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Text(l.iconLabel, style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 6),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final e in kCategoryIcons.entries)
                        Semantics(
                          button: true,
                          selected: e.key == icon,
                          label: e.key,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => setState(() => icon = e.key),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: e.key == icon ? Theme.of(ctx).colorScheme.primary : ctx.colors.track,
                              foregroundColor: Theme.of(ctx).colorScheme.onSurface,
                              child: Icon(e.value),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: name.text.trim().isEmpty
                ? null
                : () async {
                    final db = ref.read(databaseProvider);
                    String id;
                    if (cat == null) {
                      id = await db.addCategory(name: name.text, kind: kind, icon: icon);
                    } else {
                      id = cat.id;
                      // Danh mục có sẵn giữ tên dịch theo ngôn ngữ nếu người dùng không đổi tên.
                      final changed = name.text.trim() != categoryName(l, cat);
                      await db.updateCategory(cat.id, name: changed ? name.text : null, icon: icon);
                    }
                    if (ctx.mounted) Navigator.pop(ctx, id);
                  },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}

/// Quản lý danh mục: thêm, đổi tên/biểu tượng, ẩn khỏi màn nhập.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  int _kind = kindExpense;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final cats = (ref.watch(categoriesProvider).value ?? const <Category>[]).where((c) => c.kind == _kind).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.categories)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryEditor(context, ref, kind: _kind),
        icon: const Icon(Icons.add),
        label: Text(l.newCategory),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: kindExpense, label: Text(l.expense)),
                ButtonSegment(value: kindIncome, label: Text(l.income)),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final c in cats)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: context.colors.track,
                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                        child: Icon(categoryIcon(c)),
                      ),
                      title: Text(categoryName(l, c),
                          style: TextStyle(color: c.hidden ? context.colors.mute : null)),
                      subtitle: c.hidden ? Text(l.hiddenTag) : null,
                      onTap: () => showCategoryEditor(context, ref, cat: c, kind: _kind),
                      trailing: Semantics(
                        label: l.showInList,
                        child: Switch(
                          value: !c.hidden,
                          onChanged: (v) => ref.read(databaseProvider).setCategoryHidden(c.id, !v),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
