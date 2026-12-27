import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/notif_intake.dart';
import 'package:tuiam/data/database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const bank = 'com.vcb.app';
  const tin = 'TK 0011*** +500.000 VND luc 27-12-2026 10:00. ND: LUONG';

  test('công tắc tắt hoặc app lạ thì không đọc', () {
    expect(shouldReadNotification(enabled: false, allowedPackages: {bank}, packageName: bank, text: tin), false);
    expect(shouldReadNotification(enabled: true, allowedPackages: {bank}, packageName: 'x.y', text: tin), false);
    expect(shouldReadNotification(enabled: true, allowedPackages: {bank}, packageName: bank, text: ' '), false);
    expect(shouldReadNotification(enabled: true, allowedPackages: {bank}, packageName: bank, text: tin), true);
  });

  test('giữ tạm tối đa 72 giờ', () {
    final t = DateTime(2026, 12, 27, 10);
    expect(notifStillKept(t, t.add(const Duration(hours: 72))), true);
    expect(notifStillKept(t, t.add(const Duration(hours: 72, minutes: 1))), false);
  });

  test('thông báo ngân hàng đã chọn -> 1 nháp; tắt công tắc -> không; OTP -> không', () async {
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    expect(await db.addPendingFromNotification(enabled: false, allowedPackages: {bank}, packageName: bank, text: tin), 0);
    expect(await db.addPendingFromNotification(enabled: true, allowedPackages: {bank}, packageName: 'other', text: tin), 0);
    expect(await db.addPendingFromNotification(enabled: true, allowedPackages: {bank}, packageName: bank, text: 'Ma OTP 123456 cua ban'), 0);
    expect(await db.addPendingFromNotification(enabled: true, allowedPackages: {bank}, packageName: bank, text: tin), 1);
  });
}
