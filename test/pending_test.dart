import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/data/database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory(), deviceId: 'test'));
  tearDown(() => db.close());

  // Tin GIẢ LẬP theo docs/07a.
  const vcb = 'Số dư TK VCB 0011001234567 -45,000 VND lúc 12-12-2026 07:30:00. Số dư 2,000,000 VND. Ref AB12.ca phe sang';
  const mb = 'TK 0123456789|GD: +15,000,000VND 10/12/26 09:00|SD: 17,000,000VND|ND: LUONG T12';
  const otp = 'Ma OTP cua ban la 123456. Khong chia se cho bat ky ai. Giao dich 2,000,000 VND';

  test('dán nhiều tin: nhận giao dịch, bỏ OTP, gợi ý danh mục, không lưu số tài khoản', () async {
    final r = await db.addPendingsFromText('$vcb\n\n$mb\n\n$otp', now: DateTime(2026, 12, 13));
    expect((r.added, r.duplicate, r.rejected), (2, 0, 1));
    final p = await db.watchPendings().first;
    expect(p.map((e) => (e.amount, e.kind, e.categoryId)).toList(), [
      (45000, kindExpense, 'seed_food'),
      (15000000, kindIncome, 'seed_salary'),
    ]);
    expect(p.first.occurredAt, DateTime(2026, 12, 12, 7, 30));
    for (final e in p) {
      expect(e.note.contains('0011001234567') || e.note.contains('0123456789'), isFalse);
    }
  });

  test('dán lại cùng tin: bỏ trùng; ghi rồi dán lại vẫn bỏ trùng', () async {
    await db.addPendingsFromText(vcb);
    expect((await db.addPendingsFromText(vcb)).duplicate, 1);
    final id = (await db.watchPendings().first).single.id;
    await db.confirmPending(id);
    expect(await db.watchPendings().first, isEmpty);
    final tx = (await db.watchTransactions().first).single;
    expect((tx.amount, tx.note, tx.occurredAt), (45000, 'ca phe sang', DateTime(2026, 12, 12, 7, 30)));
    expect((await db.addPendingsFromText(vcb)).duplicate, 1);
  });

  test('hoàn tác Nhận và Bỏ: khoản chờ trở lại, giao dịch vừa ghi bị xoá mềm', () async {
    await db.addPendingsFromText(vcb);
    final p = (await db.watchPendings().first).single;
    final txId = await db.confirmPending(p.id);
    await db.restorePending(p, txId: txId);
    expect((await db.watchPendings().first).single.id, p.id);
    expect(await db.watchTransactions().first, isEmpty);
    await db.dismissPending(p.id);
    expect(await db.watchPendings().first, isEmpty);
    await db.restorePending(p);
    expect((await db.watchPendings().first).single.amount, 45000);
  });

  test('học danh mục từ lựa chọn trước; bỏ khoản chờ', () async {
    await db.addTransaction(amount: 1, kind: kindExpense, categoryId: 'seed_kids', note: 'ca phe sang');
    await db.addPendingsFromText(vcb);
    final p = (await db.watchPendings().first).single;
    expect(p.categoryId, 'seed_kids');
    await db.updatePending(p.id, categoryId: 'seed_fun');
    expect((await db.watchPendings().first).single.categoryId, 'seed_fun');
    await db.dismissPending(p.id);
    expect(await db.watchPendings().first, isEmpty);
  });

  String tin(String hhmm) => 'TK 0123456789|GD: -50,000VND 12/12/26 $hhmm|SD: 1,000,000VND|ND: ca phe';

  test('trùng ≤10 phút bỏ; 10 phút–3 giờ vẫn vào chờ và báo similar; xa hơn là khoản mới', () async {
    await db.addPendingsFromText(tin('08:00'));
    final a = await db.addPendingsFromText(tin('08:09'));
    expect((a.added, a.duplicate, a.similar), (0, 1, 0));
    final b = await db.addPendingsFromText(tin('09:30'));
    expect((b.added, b.duplicate, b.similar), (1, 0, 1));
    final c = await db.addPendingsFromText(tin('20:00'));
    expect((c.added, c.duplicate, c.similar), (1, 0, 0));
  });
}
