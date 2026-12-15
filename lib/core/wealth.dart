/// Tính toán cho tab Sổ: tài sản, sổ tiết kiệm, vay, quỹ khẩn cấp. Tiền là số nguyên đồng.
library;

/// Ngày đáo hạn: cộng [termMonths] tháng, ngày lớn hơn số ngày của tháng đích thì lùi về cuối tháng.
DateTime depositMaturity(DateTime start, int termMonths) {
  final y = start.year, m = start.month + termMonths;
  final dim = DateTime(y, m + 1, 0).day;
  return DateTime(y, m, start.day > dim ? dim : start.day);
}

/// Lãi cả kỳ (lãi đơn, trả cuối kỳ): gốc × lãi suất năm × số tháng / 12.
int depositInterest(int principal, double ratePercent, int termMonths) =>
    (principal * ratePercent / 100 * termMonths / 12).round();

/// Lãi dồn tích đến [today] theo ngày thực tế/365, không quá lãi cả kỳ; đã đáo hạn thì bằng lãi cả kỳ.
/// Ước tính để tính tài sản ròng.
int depositAccrued(int principal, double ratePercent, DateTime start, int termMonths, DateTime today) {
  final end = depositMaturity(start, termMonths);
  final cap = depositInterest(principal, ratePercent, termMonths);
  if (!today.isBefore(end)) return cap; // đã đáo hạn: đủ lãi cả kỳ
  final days = today.difference(start).inDays;
  if (days <= 0) return 0;
  final v = (principal * ratePercent / 100 * days / 365).round();
  return v > cap ? cap : v;
}

/// Giá trị tài sản = số lượng × giá một đơn vị (giá người dùng nhập).
int assetValue(double quantity, int unitPrice) => (quantity * unitPrice).round();

/// Số lượng vàng làm tròn về bước nhỏ nhất 1/100 chỉ (1 lượng = 10 chỉ nên lượng làm tròn 3 số lẻ).
/// Giữ số thực trong DB nhưng mọi giá trị ghi vào đều nằm trên lưới này, nên không trôi số khi cộng/nhân.
double normalizeGoldQuantity(double quantity, String unit) {
  final scale = unit == 'luong' ? 1000 : 100;
  return (quantity * scale).round() / scale;
}

/// Lãi/lỗ % so với tiền mua (1 chữ số thập phân), null khi chưa nhập tiền mua.
double? gainPercent(int value, int cost) => cost <= 0 ? null : ((value - cost) * 1000 / cost).round() / 10;

/// Quỹ khẩn cấp đủ mấy tháng chi (1 chữ số thập phân), null nếu chưa có chi trung bình.
double? emergencyMonths(int saved, int avgMonthlyExpense) =>
    avgMonthlyExpense <= 0 ? null : (saved * 10 / avgMonthlyExpense).floor() / 10;

class NetWorth {
  const NetWorth({this.assets = 0, this.deposits = 0, this.lent = 0, this.borrowed = 0});
  final int assets, deposits, lent, borrowed;
  int get total => assets + deposits + lent - borrowed;
}
