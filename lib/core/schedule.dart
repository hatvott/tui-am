import '../data/database.dart';

/// Ngày đến hạn kế tiếp của khoản định kỳ (từ hôm nay trở đi), null nếu đã tắt.
DateTime? nextDue(Recurring r, DateTime today) {
  if (!r.active) return null;
  final t = DateTime(today.year, today.month, today.day);
  final nowIdx = t.year * 12 + t.month - 1;
  var idx = (r.lastMonthIndex ?? r.startMonthIndex - 1) + 1;
  if (idx < r.startMonthIndex) idx = r.startMonthIndex;
  if (idx < nowIdx) idx = nowIdx; // tháng cũ đã quá hạn sẽ được sinh khi mở app
  for (var i = 0; i < 2; i++, idx++) {
    final y = idx ~/ 12, m = idx % 12 + 1;
    final dim = DateTime(y, m + 1, 0).day;
    final d = DateTime(y, m, r.dayOfMonth > dim ? dim : r.dayOfMonth);
    if (!d.isBefore(t)) return d;
  }
  return null;
}
