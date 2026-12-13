import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Ô nhập tiền gõ tự nhiên ("5tr", "500k", "1.200.000"), hiện số đã đọc bên dưới.
class MoneyField extends StatelessWidget {
  const MoneyField({super.key, required this.controller, required this.label, this.onChanged, this.autofocus = false});
  final TextEditingController controller;
  final String label;
  final VoidCallback? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final v = parseAmount(controller.text);
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: (_) => onChanged?.call(),
      decoration: InputDecoration(
        labelText: label,
        hintText: l.amountHint,
        helperText: v == null ? null : formatDong(v),
        helperStyle: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular),
      ),
    );
  }
}

/// Nút chọn ngày: "Ngày: 13/12/2026".
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onPicked, this.clearable = false, this.emptyLabel});
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onPicked;
  final bool clearable;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
          icon: const Icon(Icons.event_outlined),
          label: Text('$label: ${value == null ? (emptyLabel ?? '—') : fmtDate(value!)}'),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(1990),
              lastDate: DateTime(2100),
            );
            if (d != null) onPicked(d);
          },
        ),
      ),
      if (clearable && value != null)
        IconButton(
          tooltip: AppL10n.of(context).clearFilter,
          icon: const Icon(Icons.close),
          onPressed: () => onPicked(null),
        ),
    ]);
  }
}

/// Bảng nhập từ dưới lên: tiêu đề, các ô, nút Lưu (bật khi [canSave]).
Future<void> showFormSheet(
  BuildContext context, {
  required String title,
  required List<Widget> Function(BuildContext ctx, StateSetter setState) fields,
  required bool Function() canSave,
  required Future<void> Function() onSave,
  Widget? extraAction,
}) {
  final l = AppL10n.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final f in fields(ctx, setState)) ...[f, const SizedBox(height: 12)],
                Row(children: [
                  ?extraAction,
                  const Spacer(),
                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: canSave()
                        ? () async {
                            await onSave();
                            if (ctx.mounted) Navigator.pop(ctx);
                          }
                        : null,
                    child: Text(l.save),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Danh sách rỗng: biểu tượng + một câu hướng dẫn.
class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(children: [
          Icon(icon, size: 48, color: context.colors.mute),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: TextStyle(color: context.colors.mute)),
        ]),
      );
}
