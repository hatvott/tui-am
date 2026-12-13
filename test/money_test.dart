import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/money.dart';

void main() {
  group('formatDong', () {
    test('vi dùng dấu chấm, en dùng dấu phẩy', () {
      expect(formatDong(1234000), '1.234.000đ');
      expect(formatDong(1234000, locale: 'en'), '1,234,000đ');
      expect(formatDong(0), '0đ');
      expect(formatDong(999), '999đ');
    });
    test('dấu', () {
      expect(formatDong(-45000), '−45.000đ');
      expect(formatDong(45000, sign: true), '+45.000đ');
      expect(formatDong(0, sign: true), '0đ');
    });
  });

  group('bàn phím tiền', () {
    test('thêm chữ số, 000, bỏ số 0 đầu', () {
      expect(appendDigits('', '0'), '');
      expect(appendDigits('', '000'), '');
      expect(appendDigits('45', '000'), '45000');
      expect(appendDigits('', '5'), '5');
    });
    test('chặn quá 11 chữ số', () {
      expect(appendDigits('99999999999', '1'), '99999999999');
      expect(appendDigits('99999999', '000'), '99999999000');
      expect(appendDigits('999999999', '000'), '999999999');
    });
    test('xoá lùi và đổi sang số', () {
      expect(backspaceDigits('450'), '45');
      expect(backspaceDigits(''), '');
      expect(digitsToAmount(''), 0);
      expect(digitsToAmount('45000'), 45000);
    });
  });

  group('parseAmount', () {
    const cases = {
      '45k': 45000,
      '45K': 45000,
      '1tr': 1000000,
      '1tr2': 1200000,
      '1tr25': 1250000,
      '1,5tr': 1500000,
      '1.5tr': 1500000,
      '2 triệu': 2000000,
      '2k5': 2500,
      '50.000': 50000,
      '50,000': 50000,
      '50000': 50000,
      '50000đ': 50000,
      '1.234.567đ': 1234567,
      '3tỷ': 3000000000,
    };
    cases.forEach((input, expected) {
      test('"$input" = $expected', () => expect(parseAmount(input), expected));
    });
    for (final bad in ['', 'abc', '0', '0k', '1.5', '1k2345', '1tr2.5', '999999999999', '12abc']) {
      test('"$bad" không đọc được', () => expect(parseAmount(bad), isNull));
    }
  });

  group('parseQuickText', () {
    test('số tiền ở cuối', () {
      final q = parseQuickText('cà phê 45k');
      expect(q.amount, 45000);
      expect(q.note, 'cà phê');
    });
    test('số tiền ở giữa/đầu, số người không bị nhầm', () {
      expect(parseQuickText('ăn 2 người 150k').amount, 150000);
      expect(parseQuickText('ăn 2 người 150k').note, 'ăn 2 người');
      expect(parseQuickText('45k cà phê').note, 'cà phê');
    });
    test('số và đơn vị rời nhau', () {
      final q = parseQuickText('đóng học phí 2 triệu');
      expect(q.amount, 2000000);
      expect(q.note, 'đóng học phí');
    });
    test('không có số tiền', () {
      final q = parseQuickText('  mua  rau ');
      expect(q.amount, isNull);
      expect(q.note, 'mua rau');
    });
  });
}
