import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/trend.dart';

void main() {
  final prev = [
    {'a': 1000000, 'b': 500000},
    {'a': 1100000, 'b': 500000},
    {'a': 900000, 'b': 500000},
  ];
  test('tăng mạnh so với trung bình thì báo', () {
    final r = categoryShifts(current: {'a': 1500000, 'b': 520000}, previous: prev, monthDone: false);
    expect(r.length, 1);
    expect(r.first.categoryId, 'a');
    expect(r.first.pct, 50);
    expect(r.first.isUp, true);
  });
  test('giảm chỉ báo khi tháng đã xong', () {
    expect(categoryShifts(current: {'a': 500000, 'b': 500000}, previous: prev, monthDone: false), isEmpty);
    final r = categoryShifts(current: {'a': 500000, 'b': 500000}, previous: prev, monthDone: true);
    expect(r.single.isUp, false);
  });
  test('ít dữ liệu hoặc chênh nhỏ thì không báo', () {
    expect(categoryShifts(current: {'c': 900000}, previous: [{'c': 100000}, {}, {}], monthDone: true), isEmpty);
    expect(categoryShifts(current: {'d': 140000}, previous: [{'d': 50000}, {'d': 50000}, {'d': 50000}], monthDone: true), isEmpty);
  });
}
