/// Nhắc biến động chi theo danh mục so với trung bình 3 tháng trước.
library;

class CategoryShift {
  const CategoryShift(this.categoryId, this.current, this.average, this.pct);
  final String categoryId;
  final int current;
  final int average;

  /// % chênh so với trung bình (dương = tăng).
  final int pct;
  bool get isUp => pct > 0;
}

/// [current]: chi tháng này theo danh mục; [previous]: tối đa 3 tháng trước (mỗi tháng một bản đồ).
/// Chỉ xét danh mục có dữ liệu ở ≥2 tháng trước, chênh ≥30% và ≥[minDiff] đồng.
/// Giảm chỉ báo khi [monthDone] (tháng đã kết thúc), vì tháng đang chạy chưa chi hết.
List<CategoryShift> categoryShifts({
  required Map<String, int> current,
  required List<Map<String, int>> previous,
  required bool monthDone,
  int minDiff = 100000,
}) {
  final ids = {...current.keys, for (final m in previous) ...m.keys};
  final out = <CategoryShift>[];
  for (final id in ids) {
    final withData = previous.where((m) => (m[id] ?? 0) > 0).length;
    if (withData < 2) continue;
    final avg = (previous.fold<int>(0, (a, m) => a + (m[id] ?? 0)) / previous.length).round();
    final cur = current[id] ?? 0;
    final diff = cur - avg;
    if (diff.abs() < minDiff || avg <= 0) continue;
    final pct = (diff * 100 / avg).round();
    if (pct.abs() < 30) continue;
    if (diff < 0 && !monthDone) continue;
    out.add(CategoryShift(id, cur, avg, pct));
  }
  out.sort((a, b) => (b.current - b.average).abs().compareTo((a.current - a.average).abs()));
  return out.take(3).toList();
}
