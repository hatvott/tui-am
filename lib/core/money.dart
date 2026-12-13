/// Tiền lưu bằng số nguyên đồng. Không dùng double.
library;

/// Số chữ số tối đa khi nhập (khớp DESIGN.md: 11 chữ số).
const int kMaxAmountDigits = 11;
const int kMaxAmount = 99999999999;

/// "1.234.000đ" (vi) hoặc "1,234,000đ" (en).
String formatDong(int amount, {String locale = 'vi', bool sign = false}) {
  final sep = locale.startsWith('vi') ? '.' : ',';
  final digits = amount.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(sep);
    buf.write(digits[i]);
  }
  final prefix = amount < 0 ? '−' : (sign && amount > 0 ? '+' : '');
  return '$prefix${buf.toString()}đ';
}

/// Thêm chữ số từ bàn phím vào chuỗi đang nhập ("0", "00", "000" được phép).
/// Bỏ số 0 đứng đầu, cắt ở [kMaxAmountDigits].
String appendDigits(String current, String input) {
  var next = current + input;
  next = next.replaceFirst(RegExp(r'^0+'), '');
  if (next.length > kMaxAmountDigits) return current;
  return next;
}

String backspaceDigits(String current) =>
    current.isEmpty ? current : current.substring(0, current.length - 1);

int digitsToAmount(String digits) => digits.isEmpty ? 0 : int.parse(digits);

const _thousand = {'k', 'nghìn', 'nghin', 'ngàn', 'ngan'};
const _million = {'tr', 'triệu', 'trieu', 'm', 'củ', 'cu'};
const _billion = {'tỷ', 'ty', 'tỉ', 'ti', 'b'};

int? _unitValue(String u) {
  if (_thousand.contains(u)) return 1000;
  if (_million.contains(u)) return 1000000;
  if (_billion.contains(u)) return 1000000000;
  return null;
}

/// Đọc một số tiền người Việt hay gõ: "45k", "1tr2" (=1.200.000), "1,5tr",
/// "2 triệu", "50.000", "50000đ". Trả null nếu không đọc được, bằng 0,
/// hoặc vượt [kMaxAmount].
int? parseAmount(String raw) {
  var s = raw.trim().toLowerCase();
  s = s.replaceAll(RegExp(r'\s+'), '');
  s = s.replaceFirst(RegExp(r'(đồng|vnđ|vnd|đ|d)$'), '');
  if (s.isEmpty) return null;

  int? result;
  // Có đơn vị: 45k, 1,5tr, 1tr2, 2triệu
  final withUnit = RegExp(r'^(\d+(?:[.,]\d+)?)([^\d.,]+)(\d+)?$').firstMatch(s);
  if (withUnit != null) {
    final unit = _unitValue(withUnit.group(2)!);
    if (unit == null) return null;
    final numText = withUnit.group(1)!.replaceAll(',', '.');
    final tail = withUnit.group(3);
    final parts = numText.split('.');
    if (parts.length > 2) return null;
    // Tính bằng số nguyên: phần nguyên * unit + phần lẻ * unit / 10^len
    var total = int.parse(parts[0]) * unit;
    final frac = parts.length == 2 ? parts[1] : (tail ?? '');
    if (parts.length == 2 && tail != null) return null;
    if (frac.isNotEmpty) {
      var scale = unit;
      var f = 0;
      for (final ch in frac.split('')) {
        scale ~/= 10;
        if (scale == 0) return null; // quá chi tiết (vd 1k234)
        f += int.parse(ch) * scale;
      }
      total += f;
    }
    result = total;
  } else if (RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(s)) {
    result = int.parse(s.replaceAll(RegExp(r'[.,]'), ''));
  } else if (RegExp(r'^\d+$').hasMatch(s)) {
    result = int.tryParse(s);
  }
  if (result == null || result <= 0 || result > kMaxAmount) return null;
  return result;
}

class QuickText {
  const QuickText({required this.amount, required this.note});
  final int? amount;
  final String note;
}

/// "cà phê 45k" -> (45000, "cà phê"). Lấy số tiền cuối cùng đọc được;
/// phần còn lại là ghi chú. "ăn trưa 2 triệu" cũng đọc được (số + đơn vị rời).
QuickText parseQuickText(String text) {
  final tokens = text.trim().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  for (var i = tokens.length - 1; i >= 0; i--) {
    // thử ghép với token trước nếu token là đơn vị rời ("2 triệu")
    if (i > 0 && _unitValue(tokens[i].toLowerCase()) != null) {
      final a = parseAmount('${tokens[i - 1]}${tokens[i]}');
      if (a != null) {
        return QuickText(amount: a, note: _join(tokens, skip: {i - 1, i}));
      }
    }
    final a = parseAmount(tokens[i]);
    if (a != null) return QuickText(amount: a, note: _join(tokens, skip: {i}));
  }
  return QuickText(amount: null, note: tokens.join(' '));
}

String _join(List<String> tokens, {required Set<int> skip}) => [
      for (var i = 0; i < tokens.length; i++)
        if (!skip.contains(i)) tokens[i]
    ].join(' ');
