import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

/// Đầu màn thống nhất: tiêu đề trái, phụ đề (tháng), các nút bên phải (lỗi #10 rà soát).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });
  final String title;
  final Widget? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap),
        child: Row(
          children: [
            Flexible(
              flex: 3,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const Spacer(),
            if (subtitle != null) Flexible(flex: 2, child: subtitle!),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class HeaderIcon extends StatelessWidget {
  const HeaderIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
    icon: Icon(icon),
    onPressed: onPressed,
  );
}

/// Chọn tháng: ‹ Tháng 12/2026 ›
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.label,
    required this.onShift,
    required this.canNext,
  });
  final String label;
  final void Function(int) onShift;
  final bool canNext;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Row(
      children: [
        HeaderIcon(
          icon: Icons.chevron_left,
          tooltip: l.previousMonth,
          onPressed: () => onShift(-1),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        HeaderIcon(
          icon: Icons.chevron_right,
          tooltip: l.nextMonth,
          onPressed: canNext ? () => onShift(1) : null,
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (action != null) Flexible(child: action!),
      ],
    ),
  );
}

/// Thanh tiến độ bo tròn; [warn] tô màu chi (gần/vượt hạn mức).
class Meter extends StatelessWidget {
  const Meter({super.key, required this.value, this.color, this.height = 10});
  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${(value.clamp(0, 1) * 100).round()}%',
    excludeSemantics: true,
    child: DecoratedBox(
      // Viền nâu (chế độ sáng) để thanh cam đạt tương phản 3:1 với nền.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: context.colors.accBorder, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
          value: value.clamp(0, 1).toDouble(),
          minHeight: height,
          backgroundColor: context.colors.track,
          color: color ?? Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

/// Hỏi một số tiền (gõ "5tr", "500k", "1.200.000"). Trả 0 khi bấm "Bỏ", null khi huỷ.
Future<int?> askAmount(
  BuildContext context, {
  required String title,
  int? initial,
  bool allowRemove = false,
}) {
  final l = AppL10n.of(context);
  final ctl = TextEditingController(
    text: initial == null || initial == 0
        ? ''
        : formatDong(initial).replaceAll('đ', ''),
  );
  return showDialog<int>(
    context: context,
    builder: (ctx) {
      int? parsed() => parseAmount(ctl.text);
      return StatefulBuilder(
        builder: (ctx, setState) {
          final v = parsed();
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: ctl,
                  autofocus: true,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: l.amountLabel,
                    hintText: l.amountHint,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (v != null) Navigator.of(ctx).pop(v);
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  v == null ? ' ' : formatDong(v),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFeatures: tabular,
                  ),
                ),
              ],
            ),
            actions: [
              if (allowRemove && (initial ?? 0) > 0)
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(0),
                  child: Text(l.removeLimit),
                ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: v == null ? null : () => Navigator.of(ctx).pop(v),
                child: Text(l.save),
              ),
            ],
          );
        },
      );
    },
  );
}
