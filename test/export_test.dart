import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/data/export.dart';

Transaction tx(String id, int amount, int kind, String cat, DateTime at, [String note = '']) => Transaction(
      id: id,
      amount: amount,
      kind: kind,
      categoryId: cat,
      note: note,
      occurredAt: at,
      createdAt: at,
      updatedAt: at,
      deviceId: 't',
    );

const labels = ReportLabels(
  title: 'Báo cáo thu chi',
  summary: 'Tổng hợp',
  transactions: 'Giao dịch',
  byMonth: 'Theo tháng',
  byCategory: 'Chi theo nhóm',
  date: 'Ngày',
  type: 'Loại',
  category: 'Nhóm',
  amount: 'Số tiền',
  note: 'Ghi chú',
  income: 'Thu',
  expense: 'Chi',
  net: 'Còn lại',
  month: 'Tháng',
  share: 'Tỷ trọng',
  generated: 'Lập ngày',
  footer: 'Túi Ấm · dữ liệu chỉ trên máy',
);

void main() {
  final txs = [
    tx('1', 45000, kindExpense, 'food', DateTime(2026, 11, 3), 'Cà phê'),
    tx('2', 1000000, kindExpense, 'kids', DateTime(2026, 11, 5), 'Học phí'),
    tx('3', 15000000, kindIncome, 'salary', DateTime(2026, 11, 10)),
    tx('4', 155000, kindExpense, 'food', DateTime(2026, 12, 1), 'Chợ'),
  ];
  final names = {'food': 'Ăn uống', 'kids': 'Con cái', 'salary': 'Lương'};
  final period = ReportPeriod(DateTime(2026, 11, 1), DateTime(2027, 1, 1));

  test('tổng hợp theo tháng và theo nhóm chi', () {
    final s = summarize(txs, names);
    expect(s.income, 15000000);
    expect(s.expense, 1200000);
    expect(s.months.map((m) => [m.month.month, m.income, m.expense]).toList(), [
      [11, 15000000, 1045000],
      [12, 0, 155000],
    ]);
    expect(s.byCategory.first.name, 'Con cái');
    expect(s.byCategory.first.amount, 1000000);
    expect(s.byCategory.last.name, 'Ăn uống');
    expect(s.byCategory.last.amount, 200000);
  });

  test('Excel có 2 trang, số tiền là số (không phải chữ), tiêu đề tiếng Việt giữ dấu', () {
    final bytes = buildXlsx(txs, names, period, labels, now: DateTime(2026, 12, 14));
    final x = Excel.decodeBytes(bytes);
    expect(x.tables.keys, containsAll(['Tổng hợp', 'Giao dịch']));
    final t = x.tables['Giao dịch']!;
    expect(t.rows.first.map((c) => (c?.value as TextCellValue?)?.value.text).toList(),
        ['Ngày', 'Loại', 'Nhóm', 'Số tiền', 'Ghi chú']);
    expect(t.maxRows, 5);
    final amounts = t.rows.skip(1).map((r) => (r[3]!.value as IntCellValue).value).toList();
    expect(amounts.fold<int>(0, (a, b) => a + b), 45000 + 1000000 + 15000000 + 155000);
    // Ngày sớm nhất đứng đầu
    expect((t.rows[1][0]!.value as TextCellValue).value.text, '03/11/2026');
  });

  test('PDF dựng được với font tiếng Việt', () async {
    final reg = File('assets/fonts/NotoSans-Regular.ttf').readAsBytesSync();
    final bold = File('assets/fonts/NotoSans-Bold.ttf').readAsBytesSync();
    final pdf = await buildPdf(txs, names, period, labels,
        regular: ByteData.sublistView(reg), bold: ByteData.sublistView(bold), now: DateTime(2026, 12, 14));
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    expect(pdf.length, greaterThan(2000));
  });

  test('tên file theo kỳ', () {
    expect(reportFileName(period, 'xlsx'), 'TuiAm_baocao_202611_202612.xlsx');
    expect(reportFileName(ReportPeriod(DateTime(2026, 12, 1), DateTime(2027, 1, 1)), 'pdf'),
        'TuiAm_baocao_202612.pdf');
  });
}
