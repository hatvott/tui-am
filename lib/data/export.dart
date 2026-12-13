/// Xuất báo cáo Excel/PDF (premium). Thuần Dart, chạy trên máy, không gửi đi đâu.
library;

import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/money.dart';
import 'database.dart';

/// Kỳ báo cáo [from, to).
class ReportPeriod {
  const ReportPeriod(this.from, this.to);
  final DateTime from;
  final DateTime to;

  String get label {
    final last = to.subtract(const Duration(days: 1));
    return '${_d(from)} – ${_d(last)}';
  }
}

/// Nhãn theo ngôn ngữ đang dùng.
class ReportLabels {
  const ReportLabels({
    required this.title,
    required this.summary,
    required this.transactions,
    required this.byMonth,
    required this.byCategory,
    required this.date,
    required this.type,
    required this.category,
    required this.amount,
    required this.note,
    required this.income,
    required this.expense,
    required this.net,
    required this.month,
    required this.share,
    required this.generated,
    required this.footer,
    this.locale = 'vi',
  });
  final String title, summary, transactions, byMonth, byCategory, date, type, category, amount, note;
  final String income, expense, net, month, share, generated, footer, locale;
}

class MonthRow {
  MonthRow(this.month);
  final DateTime month;
  int income = 0, expense = 0;
}

class CategoryRow {
  CategoryRow(this.name, this.amount);
  final String name;
  int amount;
}

class ReportSummary {
  ReportSummary(this.months, this.byCategory);
  final List<MonthRow> months;
  final List<CategoryRow> byCategory;
  int get income => months.fold(0, (a, m) => a + m.income);
  int get expense => months.fold(0, (a, m) => a + m.expense);
}

String _d(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
String _m(DateTime d) => '${d.month.toString().padLeft(2, '0')}/${d.year}';
String _ym(DateTime d) => '${d.year}${d.month.toString().padLeft(2, '0')}';

String reportFileName(ReportPeriod p, String ext) {
  final last = p.to.subtract(const Duration(days: 1));
  final a = _ym(p.from), b = _ym(last);
  return 'TuiAm_baocao_${a == b ? a : '${a}_$b'}.$ext';
}

/// Tổng theo tháng (tăng dần) và chi theo nhóm (lớn nhất trước).
ReportSummary summarize(List<Transaction> txs, Map<String, String> catNames) {
  final months = <String, MonthRow>{};
  final cats = <String, CategoryRow>{};
  for (final t in txs) {
    final m = months.putIfAbsent(_ym(t.occurredAt), () => MonthRow(DateTime(t.occurredAt.year, t.occurredAt.month)));
    if (t.kind == kindIncome) {
      m.income += t.amount;
    } else {
      m.expense += t.amount;
      cats.putIfAbsent(t.categoryId, () => CategoryRow(catNames[t.categoryId] ?? '?', 0)).amount += t.amount;
    }
  }
  final ms = months.values.toList()..sort((a, b) => a.month.compareTo(b.month));
  final cs = cats.values.toList()..sort((a, b) => b.amount.compareTo(a.amount));
  return ReportSummary(ms, cs);
}

List<Transaction> _sorted(List<Transaction> txs) => [...txs]
  ..sort((a, b) {
    final c = a.occurredAt.compareTo(b.occurredAt);
    return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
  });

Uint8List buildXlsx(List<Transaction> txs, Map<String, String> catNames, ReportPeriod period, ReportLabels l,
    {required DateTime now}) {
  final s = summarize(txs, catNames);
  final x = Excel.createExcel();
  final money = CellStyle(numberFormat: NumFormat.standard_3);
  final pct = CellStyle(numberFormat: NumFormat.standard_10);
  final bold = CellStyle(bold: true);

  TextCellValue t(String v) => TextCellValue(v);

  void row(Sheet sh, List<CellValue?> cells, {List<CellStyle?>? styles}) {
    sh.appendRow(cells.isEmpty ? [TextCellValue('')] : cells);
    final r = sh.maxRows - 1;
    for (var i = 0; i < cells.length; i++) {
      final st = styles != null && i < styles.length ? styles[i] : (cells[i] is IntCellValue ? money : null);
      if (st != null) sh.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r)).cellStyle = st;
    }
  }

  final sum = x[l.summary];
  row(sum, [t(l.title)], styles: [bold]);
  row(sum, [t(period.label)]);
  row(sum, [t('${l.generated} ${_d(now)}')]);
  row(sum, []);
  row(sum, [t(l.income), IntCellValue(s.income)]);
  row(sum, [t(l.expense), IntCellValue(s.expense)]);
  row(sum, [t(l.net), IntCellValue(s.income - s.expense)]);
  row(sum, []);
  row(sum, [t(l.byMonth)], styles: [bold]);
  row(sum, [t(l.month), t(l.income), t(l.expense), t(l.net)], styles: [bold, bold, bold, bold]);
  for (final m in s.months) {
    row(sum, [t(_m(m.month)), IntCellValue(m.income), IntCellValue(m.expense), IntCellValue(m.income - m.expense)]);
  }
  row(sum, []);
  row(sum, [t(l.byCategory)], styles: [bold]);
  row(sum, [t(l.category), t(l.amount), t(l.share)], styles: [bold, bold, bold]);
  for (final c in s.byCategory) {
    row(sum, [t(c.name), IntCellValue(c.amount), DoubleCellValue(s.expense == 0 ? 0 : c.amount / s.expense)],
        styles: [null, money, pct]);
  }
  sum.setColumnWidth(0, 26);
  for (var i = 1; i <= 3; i++) {
    sum.setColumnWidth(i, 16);
  }

  final tx = x[l.transactions];
  row(tx, [t(l.date), t(l.type), t(l.category), t(l.amount), t(l.note)], styles: List.filled(5, bold));
  for (final e in _sorted(txs)) {
    row(tx, [
      t(_d(e.occurredAt)),
      t(e.kind == kindIncome ? l.income : l.expense),
      t(catNames[e.categoryId] ?? '?'),
      IntCellValue(e.amount),
      t(e.note),
    ]);
  }
  for (final (i, w) in [(0, 12.0), (1, 8.0), (2, 20.0), (3, 14.0), (4, 36.0)]) {
    tx.setColumnWidth(i, w);
  }

  x.setDefaultSheet(l.summary);
  for (final name in x.tables.keys.toList()) {
    if (name != l.summary && name != l.transactions) x.delete(name);
  }
  return Uint8List.fromList(x.encode()!);
}

Future<Uint8List> buildPdf(List<Transaction> txs, Map<String, String> catNames, ReportPeriod period, ReportLabels l,
    {required ByteData regular, required ByteData bold, required DateTime now}) {
  final s = summarize(txs, catNames);
  String m(int v) => formatDong(v, locale: l.locale);
  String pctText(double r) {
    final v = (r * 100).toStringAsFixed(1);
    return '${l.locale.startsWith('vi') ? v.replaceAll('.', ',') : v}%';
  }

  const accent = PdfColor.fromInt(0xFF2E7D5B);
  const mute = PdfColor.fromInt(0xFF6B6B6B);
  final doc = pw.Document(
    title: l.title,
    creator: 'Túi Ấm',
    theme: pw.ThemeData.withFont(base: pw.Font.ttf(regular), bold: pw.Font.ttf(bold)),
  );
  final head = pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10);
  const cell = pw.TextStyle(fontSize: 9.5);

  pw.Widget table(List<String> header, List<List<String>> rows, {Set<int> right = const {}}) =>
      pw.TableHelper.fromTextArray(
        headers: header,
        data: rows,
        headerStyle: head,
        cellStyle: cell,
        headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFEFF5F1)),
        border: const pw.TableBorder(horizontalInside: pw.BorderSide(color: PdfColor.fromInt(0xFFE3E3E3), width: .5)),
        cellAlignments: {
          for (var i = 0; i < header.length; i++) i: right.contains(i) ? pw.Alignment.centerRight : pw.Alignment.centerLeft
        },
        headerAlignments: {
          for (var i = 0; i < header.length; i++) i: right.contains(i) ? pw.Alignment.centerRight : pw.Alignment.centerLeft
        },
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      );

  pw.Widget kpi(String label, int v, PdfColor color) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
              border: pw.Border.all(color: const PdfColor.fromInt(0xFFE3E3E3)),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(label, style: const pw.TextStyle(fontSize: 9, color: mute)),
            pw.SizedBox(height: 4),
            pw.Text(m(v), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: color)),
          ]),
        ),
      );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
    footer: (c) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Text(l.footer, style: const pw.TextStyle(fontSize: 8, color: mute)),
      pw.Text('${c.pageNumber}/${c.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: mute)),
    ]),
    build: (c) => [
      pw.Text(l.title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: accent)),
      pw.SizedBox(height: 2),
      pw.Text('${period.label} · ${l.generated} ${_d(now)}', style: const pw.TextStyle(fontSize: 9, color: mute)),
      pw.SizedBox(height: 14),
      pw.Row(children: [
        kpi(l.income, s.income, accent),
        pw.SizedBox(width: 8),
        kpi(l.expense, s.expense, const PdfColor.fromInt(0xFFB4442E)),
        pw.SizedBox(width: 8),
        kpi(l.net, s.income - s.expense, PdfColors.black),
      ]),
      if (s.months.length > 1) ...[
        pw.SizedBox(height: 16),
        pw.Text(l.byMonth, style: head),
        pw.SizedBox(height: 6),
        table([l.month, l.income, l.expense, l.net],
            [for (final r in s.months) [_m(r.month), m(r.income), m(r.expense), m(r.income - r.expense)]],
            right: {1, 2, 3}),
      ],
      if (s.byCategory.isNotEmpty) ...[
        pw.SizedBox(height: 16),
        pw.Text(l.byCategory, style: head),
        pw.SizedBox(height: 6),
        table([l.category, l.amount, l.share], [
          for (final r in s.byCategory)
            [r.name, m(r.amount), pctText(s.expense == 0 ? 0 : r.amount / s.expense)]
        ], right: {1, 2}),
      ],
      pw.SizedBox(height: 16),
      pw.Text(l.transactions, style: head),
      pw.SizedBox(height: 6),
      table([l.date, l.type, l.category, l.amount, l.note], [
        for (final e in _sorted(txs))
          [
            _d(e.occurredAt),
            e.kind == kindIncome ? l.income : l.expense,
            catNames[e.categoryId] ?? '?',
            m(e.amount),
            e.note,
          ]
      ], right: {3}),
    ],
  ));
  return doc.save();
}
