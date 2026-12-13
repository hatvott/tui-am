/// Ngân sách tháng: còn được chi bao nhiêu, mỗi ngày bao nhiêu (PA2).
library;

enum BudgetLevel { ok, near, over }

class BudgetStatus {
  const BudgetStatus._(this.limit, this.spent, this.daysLeft);

  /// [today]: ngày đang xem trong tháng; số ngày còn lại tính cả hôm nay.
  factory BudgetStatus.of({required int limit, required int spent, required DateTime today}) {
    final lastDay = DateTime(today.year, today.month + 1, 0).day;
    return BudgetStatus._(limit, spent, lastDay - today.day + 1);
  }

  final int limit;
  final int spent;
  final int daysLeft;

  int get remaining => limit - spent;

  /// Mỗi ngày còn tiêu được, làm tròn xuống 1.000đ.
  int get perDay => remaining <= 0 || daysLeft <= 0 ? 0 : (remaining ~/ daysLeft) ~/ 1000 * 1000;

  double get ratio => limit <= 0 ? 0 : spent / limit;

  BudgetLevel get level => ratio > 1 ? BudgetLevel.over : (ratio >= 0.8 ? BudgetLevel.near : BudgetLevel.ok);
}
