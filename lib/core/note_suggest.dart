/// Gợi ý ghi chú từ lịch sử trên máy: cùng số tiền, cùng danh mục, cùng khung giờ/ngày trong tuần.
/// Quy tắc thuần, không mạng, không AI (docs/phuong_an/PA_20261215_2211.md).
library;

import 'search.dart';

class NoteHistoryItem {
  const NoteHistoryItem({required this.note, required this.amount, required this.categoryId, required this.occurredAt});
  final String note;
  final int amount;
  final String categoryId;
  final DateTime occurredAt;
}

int _hourGap(int a, int b) {
  final d = (a - b).abs();
  return d > 12 ? 24 - d : d;
}

/// Trả tối đa [limit] ghi chú, điểm cao trước. Ghi chú trùng (không phân biệt hoa thường, dấu) gộp lại,
/// hiện cách viết mới nhất. [amount]/[categoryId] null = chưa biết, bỏ qua tiêu chí đó.
List<String> suggestNotes(
  List<NoteHistoryItem> history, {
  int? amount,
  String? categoryId,
  required DateTime now,
  int limit = 4,
}) {
  final scores = <String, double>{};
  final latest = <String, NoteHistoryItem>{};
  for (final h in history) {
    final text = h.note.trim();
    if (text.isEmpty) continue;
    final key = foldVi(text);
    var s = 1.0; // mỗi lần dùng
    if (amount != null && h.amount == amount) s += 3;
    if (categoryId != null && h.categoryId == categoryId) s += 2;
    if (_hourGap(h.occurredAt.hour, now.hour) <= 2) s += 1.5;
    if (h.occurredAt.weekday == now.weekday) s += 1;
    final days = now.difference(h.occurredAt).inDays;
    if (days <= 30) s += 0.5;
    scores[key] = (scores[key] ?? 0) + s;
    final cur = latest[key];
    if (cur == null || h.occurredAt.isAfter(cur.occurredAt)) latest[key] = h;
  }
  final keys = scores.keys.toList()
    ..sort((a, b) {
      final c = scores[b]!.compareTo(scores[a]!);
      return c != 0 ? c : latest[b]!.occurredAt.compareTo(latest[a]!.occurredAt);
    });
  return [for (final k in keys.take(limit)) latest[k]!.note.trim()];
}
