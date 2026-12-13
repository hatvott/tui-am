/// Bóc tin biến động số dư (SMS/thông báo ngân hàng, ví) bằng quy tắc, chạy trên máy, không mạng.
/// Chuyển từ docs/_nhap/nlp/parse_bank.py (đo 100% trên 180 tin giả lập; chưa đo trên tin thật).
/// Kết quả chỉ là gợi ý: người dùng xác nhận trước khi ghi.
library;

const _from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

/// Bỏ dấu, chữ thường, GIỮ độ dài chuỗi (để cắt theo vị trí của chuỗi gốc).
String foldKeepLength(String s) {
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    final k = _from.indexOf(ch);
    b.write(k < 0 ? ch : _to[k]);
  }
  return b.toString();
}

class BankParse {
  const BankParse({this.amount, this.income, this.time, this.balance, this.content});
  final int? amount;

  /// true = tiền vào, false = tiền ra, null = không rõ.
  final bool? income;
  final DateTime? time;
  final int? balance;
  final String? content;
}

const _num = r'\d{1,3}(?:[.,]\d{3})+|\d+';
const _unit = r'(?:vnd|d)';

int _toInt(String s) => int.parse(s.replaceAll(RegExp(r'[.,]'), ''));

String _mask(String f, int a, int b) => f.substring(0, a) + ' ' * (b - a) + f.substring(b);

BankParse parseBankText(String text) {
  final t = text;
  final f = foldKeepLength(t);
  int? amount, balance;
  bool? income;
  DateTime? time;
  String? content;

  // 1. Nội dung: sau nhãn nd / noi dung / loi nhan / desc, hoặc sau "Ref xxx."
  String fWo = f;
  int? cStart, cLabel;
  final m = RegExp(r'(?<![a-z0-9])(?:noi dung|loi nhan|desc|nd)\b\s*[:\-]?\s*').firstMatch(f);
  if (m != null) {
    cStart = m.end;
    cLabel = m.start;
  } else {
    final m2 = RegExp(r'\bref\s+[a-z0-9]+\.').firstMatch(f);
    if (m2 != null) {
      cStart = m2.end;
      cLabel = m2.start;
    }
  }
  if (cStart != null) {
    var end = f.length;
    final rest = f.substring(cStart);
    for (final p in [r'\|', r'\n', r'\s+so du\b', r'(?<![a-z0-9])sd\b\s*[:]?\s*\d']) {
      final mm = RegExp(p).firstMatch(rest);
      if (mm != null && cStart + mm.start < end) end = cStart + mm.start;
    }
    final raw = t.substring(cStart, end).replaceFirst(RegExp(r'[\s.;]+$'), '').trim();
    content = raw.isEmpty ? null : raw;
    fWo = _mask(f, cLabel!, end);
  }

  // 2. Ngày giờ
  var g = fWo;
  (int, int, int)? date;
  final md = RegExp(r'(?<!\d)(\d{1,2})[/\-](\d{1,2})[/\-](\d{4}|\d{2})(?!\d)').firstMatch(g);
  if (md != null) {
    var y = int.parse(md.group(3)!);
    if (y < 100) y += 2000;
    date = (y, int.parse(md.group(2)!), int.parse(md.group(1)!));
    g = _mask(g, md.start, md.end);
  }
  final mt = RegExp(r'(?<!\d)(\d{1,2}):(\d{2})(?::(\d{2}))?(?!\d)').firstMatch(g);
  (int, int, int)? tm;
  if (mt != null) {
    tm = (int.parse(mt.group(1)!), int.parse(mt.group(2)!), int.parse(mt.group(3) ?? '0'));
    g = _mask(g, mt.start, mt.end);
  }
  if (date != null && tm != null) {
    time = DateTime(date.$1, date.$2, date.$3, tm.$1, tm.$2, tm.$3);
  }

  // 3. Số dư
  final mb = RegExp('(?<![a-z0-9])(?:so du(?: cuoi| kha dung)?|sd|bal)\\s*[:]?\\s*(?:vnd\\s?)?($_num)\\s*$_unit?')
      .firstMatch(g);
  if (mb != null) {
    balance = _toInt(mb.group(1)!);
    g = _mask(g, mb.start, mb.end);
  }

  // 4. Số tài khoản (che, không lưu)
  for (final p in [
    r'(?:the|acct|account)?\s*\*{2,}\d+',
    r'(?:tk|tai khoan|acct|account)\s*(?:vcb\s*)?[:]?\s*[\d*x]{4,}',
    r'\b\d{9,}\b',
  ]) {
    for (final ma in RegExp(p).allMatches(g).toList()) {
      g = _mask(g, ma.start, ma.end);
    }
  }

  // 5. Số tiền (bỏ số có đơn vị ngoại tệ)
  final signed = RegExp('(?<![\\w.,])([+\\-])\\s?($_num)(?!\\d)(?:\\.\\d{2}(?!\\d))?(?!\\s?(?:usd|\\\$|eur))(?:\\s?$_unit\\b)?')
      .firstMatch(g);
  if (signed != null) {
    amount = _toInt(signed.group(2)!);
    income = signed.group(1) == '+';
  } else {
    final mu = RegExp('(?<![\\w.,])($_num)(?:\\.\\d{2}(?!\\d))?\\s?$_unit\\b').firstMatch(g) ??
        RegExp('\\bvnd\\s?($_num)(?!\\d)').firstMatch(g);
    if (mu != null) {
      amount = _toInt(mu.group(1)!);
    } else {
      final mn = RegExp(r'(?<![\w.,])(\d{1,3}(?:[.,]\d{3})+)(?![\w.,])').firstMatch(g);
      if (mn != null) amount = _toInt(mn.group(1)!);
    }
  }

  // 6. Chiều tiền nếu chưa có dấu
  if (income == null) {
    if (RegExp(r'\b(giam|chuyen|thanh toan|ghi no|rut|tru|chi tieu|debited|debit)\b').hasMatch(g)) {
      income = false;
    } else if (RegExp(r'\b(tang|nhan|ghi co|hoan tien|nap|credited|credit)\b').hasMatch(g)) {
      income = true;
    }
  }
  return BankParse(amount: amount, income: income, time: time, balance: balance, content: content);
}

final _negMark = RegExp(
    r'http|www\.|\botp\b|ma xac thuc|uu dai|trung thuong|den han|vui long|cuoc phi du kien|tai xe|khong chia se');

/// Chỉ nhận là giao dịch khi có số tiền + chiều + (thời điểm, số dư hoặc "bạn đã/thành công"),
/// và không có dấu hiệu OTP, quảng cáo, liên kết, nhắc nợ, lừa đảo.
bool isBankTransaction(String text, BankParse p) {
  final f = foldKeepLength(text);
  if (p.amount == null || p.amount! <= 0 || p.income == null) return false;
  if (_negMark.hasMatch(f)) return false;
  return p.time != null || p.balance != null || RegExp(r'thanh cong|ban da|ban vua|nhan duoc').hasMatch(f);
}

/// Tách một khối dán nhiều tin (mỗi tin cách nhau dòng trống) thành từng tin.
List<String> splitMessages(String pasted) => pasted
    .split(RegExp(r'\n\s*\n'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();
