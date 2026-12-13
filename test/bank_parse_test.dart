import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/bank_parse.dart';
import 'package:tuiam/core/category_suggest.dart';

/// Dữ liệu GIẢ LẬP (docs/_nhap/nlp/data), không có tin thật. Kỳ vọng khớp bản Python.
List<Map<String, dynamic>> load(String name) => File('test/fixtures/$name')
    .readAsLinesSync()
    .where((l) => l.trim().isNotEmpty)
    .map((l) => jsonDecode(l) as Map<String, dynamic>)
    .toList();

String norm(String? s) =>
    s == null ? '' : foldKeepLength(s).replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'^[ .;|:,]+|[ .;|:,]+$'), '');

List<String> diff(BankParse p, Map<String, dynamic> w) {
  final e = <String>[];
  if (p.amount != w['amount']) e.add('amount ${p.amount} != ${w['amount']}');
  final dir = p.income == null ? null : (p.income! ? 'in' : 'out');
  if (dir != w['dir']) e.add('dir $dir != ${w['dir']}');
  final time = p.time?.toIso8601String().substring(0, 19);
  if (time != w['time']) e.add('time $time != ${w['time']}');
  if (p.balance != w['balance']) e.add('balance ${p.balance} != ${w['balance']}');
  if (norm(p.content) != norm(w['content'] as String?)) e.add('content "${p.content}" != "${w['content']}"');
  return e;
}

void main() {
  for (final file in ['bank_dev.jsonl', 'bank_bien_the.jsonl']) {
    test('bóc đúng mọi trường: $file', () {
      final errs = <String>[];
      final rows = load(file);
      for (final r in rows) {
        final p = parseBankText(r['text'] as String);
        final d = diff(p, r['truth'] as Map<String, dynamic>);
        if (d.isNotEmpty) errs.add('${r['id']}: ${d.join('; ')}');
        if (!isBankTransaction(r['text'] as String, p)) errs.add('${r['id']}: bị từ chối');
      }
      expect(errs, isEmpty, reason: errs.join('\n'));
      expect(rows.length, greaterThanOrEqualTo(36));
    });
  }

  test('bộ khó: 12 giao dịch đúng, 10 tin rác bị từ chối', () {
    final errs = <String>[];
    var txn = 0, neg = 0;
    for (final r in load('bank_kho.jsonl')) {
      final w = r['truth'] as Map<String, dynamic>;
      final p = parseBankText(r['text'] as String);
      final ok = isBankTransaction(r['text'] as String, p);
      if (w['txn'] == true) {
        txn++;
        final d = diff(p, w);
        if (!ok || d.isNotEmpty) errs.add('${r['id']}: ${ok ? '' : 'bị từ chối '}${d.join('; ')}');
      } else {
        neg++;
        if (ok) errs.add('${r['id']}: rác bị nhận là giao dịch');
      }
    }
    expect((txn, neg), (12, 10));
    expect(errs, isEmpty, reason: errs.join('\n'));
  });

  test('tách nhiều tin dán cùng lúc', () {
    expect(splitMessages('a\n\nb\n  \nc'), ['a', 'b', 'c']);
  });

  test('gợi ý danh mục từ ghi chú', () {
    expect(suggestCategoryCode('Cà phê sữa'), 'food');
    expect(suggestCategoryCode('đi chợ sáng'), 'market');
    expect(suggestCategoryCode('Tiền điện tháng 12'), 'bills');
    expect(suggestCategoryCode('học phí bé'), 'kids');
    expect(suggestCategoryCode('mừng cưới Lan'), 'gift');
    expect(suggestCategoryCode('LUONG T12'), 'salary');
    expect(suggestCategoryCode('đổ xăng'), 'transport');
    expect(suggestCategoryCode('NGUYEN VAN TEST chuyen khoan'), isNull);
  });
}
