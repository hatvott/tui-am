/// Phân loại tin ngân hàng so với khoản cùng số tiền, cùng chiều đã có (docs/07).
library;

enum DupLevel { none, same, maybe }

const dupSameWindow = Duration(minutes: 10);
const dupMaybeWindow = Duration(hours: 3);

/// ≤10 phút: một khoản (bỏ). Từ 10 phút đến 3 giờ: có thể trùng (vẫn vào Chờ xác nhận để người dùng quyết).
DupLevel classifyDup(DateTime a, DateTime b) {
  final gap = a.difference(b).abs();
  if (gap <= dupSameWindow) return DupLevel.same;
  if (gap <= dupMaybeWindow) return DupLevel.maybe;
  return DupLevel.none;
}

/// Mức trùng cao nhất của [when] so với danh sách giờ đã có.
DupLevel worstDup(DateTime when, Iterable<DateTime> existing) {
  var worst = DupLevel.none;
  for (final e in existing) {
    final l = classifyDup(when, e);
    if (l == DupLevel.same) return l;
    if (l == DupLevel.maybe) worst = l;
  }
  return worst;
}
