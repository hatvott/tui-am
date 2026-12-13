import 'package:flutter/material.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';

/// Một dòng giao dịch: thu có dấu + màu xanh, chi có dấu − màu chữ (không dùng đỏ).
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.tx, required this.category});
  final Transaction tx;
  final Category? category;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final isIncome = tx.kind == kindIncome;
    final name = category == null ? '' : categoryName(l, category!);
    final title = tx.note.isEmpty ? name : tx.note;
    final amountText = formatDong(isIncome ? tx.amount : -tx.amount, locale: locale, sign: true);
    return Semantics(
      label: '$title, $amountText',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: c.track,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                child: Icon(category == null ? Icons.sell_outlined : categoryIcon(category!)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    if (tx.note.isNotEmpty && name.isNotEmpty)
                      Text(name, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                amountText,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabular,
                  color: isIncome ? c.thu : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
