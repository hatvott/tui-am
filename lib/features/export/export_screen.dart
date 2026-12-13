import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/database.dart';
import '../../data/export.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../premium/premium_screen.dart';

enum ExportRange { thisMonth, lastMonth, thisYear, lastYear }

ReportPeriod periodOf(ExportRange r, DateTime now) => switch (r) {
      ExportRange.thisMonth => ReportPeriod(DateTime(now.year, now.month), DateTime(now.year, now.month + 1)),
      ExportRange.lastMonth => ReportPeriod(DateTime(now.year, now.month - 1), DateTime(now.year, now.month)),
      ExportRange.thisYear => ReportPeriod(DateTime(now.year), DateTime(now.year + 1)),
      ExportRange.lastYear => ReportPeriod(DateTime(now.year - 1), DateTime(now.year)),
    };

final _exportTxProvider = FutureProvider.family<List<Transaction>, ExportRange>((ref, r) {
  ref.watch(recentTransactionsProvider);
  final per = periodOf(r, DateTime.now());
  return ref.watch(databaseProvider).transactionsBetween(per.from, per.to);
});

ReportLabels reportLabels(AppL10n l, String locale) => ReportLabels(
      title: l.reportTitle,
      summary: l.reportSummary,
      transactions: l.reportTransactions,
      byMonth: l.reportByMonth,
      byCategory: l.reportByCategory,
      date: l.colDate,
      type: l.colType,
      category: l.colCategory,
      amount: l.colAmount,
      note: l.colNote,
      income: l.income,
      expense: l.expense,
      net: l.reportNet,
      month: l.colMonth,
      share: l.colShare,
      generated: l.reportGenerated,
      footer: l.reportFooter,
      locale: locale,
    );

/// Xuất báo cáo Excel/PDF (Premium). Chưa có Premium vẫn xem được tóm tắt kỳ, bấm xuất thì mở màn Premium.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportRange _range = ExportRange.thisMonth;
  bool _busy = false;

  Future<void> _export(String ext) async {
    final premium = ref.read(premiumProvider).value ?? false;
    if (!premium) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PremiumScreen()));
      return;
    }
    final l = AppL10n.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final box = context.findRenderObject() as RenderBox?;
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      final per = periodOf(_range, now);
      final txs = await ref.read(_exportTxProvider(_range).future);
      final cats = ref.read(categoriesProvider).value ?? const <Category>[];
      final names = {for (final c in cats) c.id: categoryName(l, c)};
      final labels = reportLabels(l, locale);
      final Uint8List bytes;
      if (ext == 'xlsx') {
        bytes = buildXlsx(txs, names, per, labels, now: now);
      } else {
        final reg = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
        final bold = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
        bytes = await buildPdf(txs, names, per, labels, regular: reg, bold: bold, now: now);
      }
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, reportFileName(per, ext)));
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile(file.path,
              mimeType: ext == 'xlsx'
                  ? 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
                  : 'application/pdf'),
        ],
        subject: l.reportTitle,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final premium = ref.watch(premiumProvider).value ?? false;
    final txs = ref.watch(_exportTxProvider(_range)).value;
    final income = txs?.where((t) => t.kind == kindIncome).fold<int>(0, (a, t) => a + t.amount) ?? 0;
    final expense = txs?.where((t) => t.kind != kindIncome).fold<int>(0, (a, t) => a + t.amount) ?? 0;
    final empty = txs != null && txs.isEmpty;
    final names = {
      ExportRange.thisMonth: l.periodThisMonth,
      ExportRange.lastMonth: l.periodLastMonth,
      ExportRange.thisYear: l.periodThisYear,
      ExportRange.lastYear: l.periodLastYear,
    };
    Widget lockIcon(IconData i) => Icon(premium ? i : Icons.lock_outline);
    return Scaffold(
      appBar: AppBar(title: Text(l.bookExport)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.exportHint, style: TextStyle(color: c.mute)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in ExportRange.values)
                  ChoiceChip(
                    label: Text(names[r]!),
                    selected: _range == r,
                    onSelected: (_) => setState(() => _range = r),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(periodOf(_range, DateTime.now()).label, style: TextStyle(color: c.mute)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  txs == null
                      ? ' '
                      : empty
                          ? l.exportEmpty
                          : l.exportPreview(
                              txs.length, formatDong(income, locale: locale), formatDong(expense, locale: locale)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!premium)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Icon(Icons.workspace_premium_outlined, size: 18, color: c.mute),
                  const SizedBox(width: 6),
                  Text(l.premiumLocked, style: TextStyle(color: c.mute)),
                ]),
              ),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy || empty ? null : () => _export('xlsx'),
                    icon: lockIcon(Icons.table_chart_outlined),
                    label: Text(l.exportExcel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _busy || empty ? null : () => _export('pdf'),
                    icon: lockIcon(Icons.picture_as_pdf_outlined),
                    label: Text(l.exportPdf),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
