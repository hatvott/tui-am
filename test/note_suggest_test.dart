import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/note_suggest.dart';

NoteHistoryItem _h(String note, int amount, String cat, DateTime t) =>
    NoteHistoryItem(note: note, amount: amount, categoryId: cat, occurredAt: t);

void main() {
  learnTests();
  final now = DateTime(2026, 12, 15, 8, 30); // thứ Ba
  test('cùng số tiền và danh mục lên đầu', () {
    final h = [
      _h('Cà phê', 45000, 'seed_food', DateTime(2026, 12, 8, 8, 10)),
      _h('Ăn trưa', 60000, 'seed_food', DateTime(2026, 12, 14, 12)),
      _h('Xăng', 45000, 'seed_transport', DateTime(2026, 12, 10, 18)),
    ];
    expect(suggestNotes(h, amount: 45000, categoryId: 'seed_food', now: now).first, 'Cà phê');
  });
  test('gộp trùng không phân biệt hoa thường/dấu, giữ cách viết mới nhất, bỏ ghi chú trống', () {
    final h = [
      _h('ca phe', 25000, 'seed_food', DateTime(2026, 12, 1, 8)),
      _h('Cà phê', 25000, 'seed_food', DateTime(2026, 12, 9, 8)),
      _h('  ', 25000, 'seed_food', DateTime(2026, 12, 9, 8)),
    ];
    expect(suggestNotes(h, now: now), ['Cà phê']);
  });
  test('khung giờ giúp phân biệt sáng/tối khi chưa nhập số tiền', () {
    final h = [
      _h('Ăn sáng', 30000, 'seed_food', DateTime(2026, 12, 14, 7, 30)),
      _h('Cơm tối', 80000, 'seed_food', DateTime(2026, 12, 14, 19)),
    ];
    expect(suggestNotes(h, now: now).first, 'Ăn sáng');
    expect(suggestNotes(h, now: DateTime(2026, 12, 15, 19, 10)).first, 'Cơm tối');
  });
  test('giới hạn số gợi ý và lịch sử rỗng', () {
    expect(suggestNotes([], now: now), isEmpty);
    final h = [for (var i = 0; i < 10; i++) _h('Việc $i', 1000 + i, 'c', DateTime(2026, 12, 1))];
    expect(suggestNotes(h, now: now, limit: 3).length, 3);
  });
}

void learnTests() {
  final t = DateTime(2026, 12, 1);
  test('học danh mục theo từ: Be 2 lần chuyển sang "Đi lại" thì lần sau gợi ý theo', () {
    final h = [
      NoteHistoryItem(note: 'Highlands Nguyễn Huệ', amount: 59000, categoryId: 'seed_food', occurredAt: t),
      NoteHistoryItem(note: 'highlands vincom', amount: 45000, categoryId: 'seed_food', occurredAt: t),
      NoteHistoryItem(note: 'Grab đi họp', amount: 70000, categoryId: 'seed_transport', occurredAt: t),
    ];
    expect(learnedCategoryFromHistory(h, 'Highlands Landmark'), 'seed_food');
    expect(learnedCategoryFromHistory(h, 'Grab về nhà'), isNull); // mới 1 lần
    expect(learnedCategoryFromHistory(h, 'xyz'), isNull);
  });
  test('lẫn lộn danh mục (<60%) thì không học', () {
    final h = [
      NoteHistoryItem(note: 'Shopee áo', amount: 1, categoryId: 'a', occurredAt: t),
      NoteHistoryItem(note: 'Shopee giày', amount: 1, categoryId: 'b', occurredAt: t),
    ];
    expect(learnedCategoryFromHistory(h, 'Shopee'), isNull);
  });
}
