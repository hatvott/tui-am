import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/features/backup/backup_screen.dart';

void main() {
  final now = DateTime(2026, 12, 14);
  test('dưới 20 khoản thì chưa nhắc', () {
    expect(needsBackupReminder(null, 19, now), isFalse);
  });
  test('đủ 20 khoản, chưa sao lưu lần nào thì nhắc', () {
    expect(needsBackupReminder(null, 20, now), isTrue);
  });
  test('sao lưu 29 ngày trước thì chưa nhắc, 30 ngày thì nhắc', () {
    expect(needsBackupReminder(DateTime(2026, 11, 15).toIso8601String(), 50, now), isFalse);
    expect(needsBackupReminder(DateTime(2026, 11, 14).toIso8601String(), 50, now), isTrue);
  });
}
