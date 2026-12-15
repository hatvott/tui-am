import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/wealth.dart';
import 'package:tuiam/data/database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('tính toán', () {
    test('đáo hạn lùi cuối tháng, lãi đơn cả kỳ, lãi dồn tích', () {
      expect(depositMaturity(DateTime(2026, 8, 31), 6), DateTime(2027, 2, 28));
      expect(depositMaturity(DateTime(2026, 12, 15), 12), DateTime(2027, 12, 15));
      // 100 triệu, 5,5%/năm, 6 tháng -> 2.750.000đ
      expect(depositInterest(100000000, 5.5, 6), 2750000);
      // 73 ngày: 100tr × 5,5% × 73/365 = 1.100.000
      expect(depositAccrued(100000000, 5.5, DateTime(2026, 1, 1), 6, DateTime(2026, 3, 15)), 1100000);
      // quá đáo hạn: không vượt lãi cả kỳ
      expect(depositAccrued(100000000, 5.5, DateTime(2026, 1, 1), 6, DateTime(2027, 1, 1)), 2750000);
    });
    test('lãi/lỗ phần trăm so với tiền mua', () {
      expect(gainPercent(103000000, 100000000), 3.0);
      expect(gainPercent(95000000, 100000000), -5.0);
      expect(gainPercent(1, 0), isNull);
    });
    test('giá trị tài sản, quỹ khẩn cấp, tài sản ròng', () {
      expect(assetValue(2.5, 8350000), 20875000);
      expect(emergencyMonths(48000000, 15000000), 3.2);
      expect(emergencyMonths(1, 0), isNull);
      expect(const NetWorth(assets: 800, deposits: 100, lent: 50, borrowed: 30).total, 920);
    });
  });

  group('sổ', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory(), deviceId: 'test'));
    tearDown(() => db.close());

    test('tài sản: thêm vàng, cập nhật giá vàng cho mọi tài sản cùng loại', () async {
      await db.addAsset(
        type: assetGold,
        name: 'Nhẫn tròn',
        quantity: 2,
        unit: 'chi',
        unitPrice: 8000000,
        cost: 15000000,
      );
      await db.addAsset(
        type: assetGold,
        name: 'Vàng cưới',
        quantity: 5,
        unit: 'chi',
        unitPrice: 8000000,
        cost: 30000000,
      );
      await db.addAsset(
        type: assetLand,
        name: 'Đất quê',
        quantity: 1,
        unit: '',
        unitPrice: 800000000,
        cost: 500000000,
      );
      expect(await db.updateGoldPrice('chi', 8350000, now: DateTime(2026, 12, 13)), 2);
      final a = await db.watchAssets().first;
      expect(a.where((x) => x.type == assetGold).map((x) => x.unitPrice).toSet(), {8350000});
      expect(a.fold<int>(0, (s, x) => s + assetValue(x.quantity, x.unitPrice)), 858450000);
    });

    test('sổ tiết kiệm: thêm, tất toán', () async {
      final id = await db.addDeposit(
        bank: 'Vietcombank',
        principal: 100000000,
        ratePercent: 5.5,
        termMonths: 6,
        startDate: DateTime(2026, 9, 15),
      );
      expect((await db.watchDeposits().first).single.bank, 'Vietcombank');
      await db.closeDeposit(id, now: DateTime(2027, 3, 15));
      expect((await db.watchDeposits().first).single.closedAt, DateTime(2027, 3, 15));
    });

    test('vay: trả dần đến hết thì đóng', () async {
      final id = await db.addLoan(
        person: 'Anh Tuấn',
        lent: true,
        amount: 5000000,
        date: DateTime(2026, 10, 1),
      );
      await db.addLoanPayment(id, 2000000, date: DateTime(2026, 11, 1));
      var l = await db.watchLoans().first;
      expect(l.single.remaining, 3000000);
      await db.addLoanPayment(id, 3000000, date: DateTime(2026, 12, 1));
      l = await db.watchLoans().first;
      expect((l.single.remaining, l.single.loan.closedAt), (0, DateTime(2026, 12, 1)));
      expect(() => db.addLoanPayment(id, 0), throwsArgumentError);
    });

    test('hiếu hỷ: ghi cả vào thu chi, lần trước theo người (không dấu), xoá thì xoá cả giao dịch', () async {
      await db.addGift(
        person: 'Lan',
        event: 'wedding',
        given: false,
        amount: 500000,
        date: DateTime(2025, 5, 1),
      );
      final id = await db.addGift(
        person: 'Lan',
        event: 'newborn',
        given: true,
        amount: 300000,
        date: DateTime(2026, 12, 1),
        alsoTransaction: true,
      );
      final last = await db.lastGiftFrom('lan');
      expect((last!.amount, last.given), (500000, false));
      final tx = await db.watchTransactions().first;
      expect((tx.single.amount, tx.single.categoryId), (300000, 'seed_gift'));
      expect(tx.single.note, 'Lan'); // không có nhãn thì giữ tên người
      await db.deleteGift(id);
      expect(await db.watchTransactions().first, isEmpty);
      expect((await db.watchGifts().first).length, 1);
    });

    test('hiếu hỷ: nhãn tự động vào ghi chú giao dịch', () async {
      await db.addGift(
        person: 'Nam',
        event: 'wedding',
        given: true,
        amount: 500000,
        date: DateTime(2026, 12, 2),
        alsoTransaction: true,
        transactionNote: 'Mừng cưới · Nam',
      );
      expect((await db.watchTransactions().first).single.note, 'Mừng cưới · Nam');
    });

    test('mục tiêu: thêm tiền, quỹ khẩn cấp là duy nhất', () async {
      final g = await db.addGoal(name: 'Xe máy cho con', target: 35000000);
      await db.addToGoal(g, 14000000);
      final e = await db.addGoal(name: 'Quỹ khẩn cấp', target: 90000000, emergency: true);
      final e2 = await db.addGoal(name: 'Quỹ 2', target: 1, emergency: true);
      final goals = await db.watchGoals().first;
      expect(goals.firstWhere((x) => x.id == g).saved, 14000000);
      expect(goals.where((x) => x.emergency).map((x) => x.id).toList(), [e2]);
      expect(e, isNot(e2));
    });

    test('chi trung bình 3 tháng đủ trước', () async {
      for (final (m, v) in [(9, 12000000), (10, 15000000), (11, 18000000)]) {
        await db.addTransaction(
          amount: v,
          kind: kindExpense,
          categoryId: 'seed_food',
          occurredAt: DateTime(2026, m, 3),
        );
      }
      expect(await db.avgMonthlyExpense(DateTime(2026, 12, 13)), 15000000);
      // chỉ có 1 tháng ghi chép trong 3 tháng: lấy đúng tháng đó
      expect(await db.avgMonthlyExpense(DateTime(2026, 10, 2)), 12000000);
      expect(await db.avgMonthlyExpense(DateTime(2026, 9, 2)), 0);
    });
  });

  test('số lượng vàng làm tròn về 1/100 chỉ, không trôi số', () async {
    expect(normalizeGoldQuantity(1.006, 'chi'), 1.01);
    expect(normalizeGoldQuantity(0.1 + 0.2, 'chi'), 0.3);
    expect(normalizeGoldQuantity(0.0004, 'luong'), 0);
    expect(normalizeGoldQuantity(1.2345, 'luong'), 1.235);
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    final id = await db.addAsset(type: assetGold, name: 'Nhẫn', quantity: 2.504, unit: 'chi', unitPrice: 7000000);
    expect((await db.watchAssets().first).single.quantity, 2.5);
    await db.updateAsset(id, quantity: 3.456);
    expect((await db.watchAssets().first).single.quantity, 3.46);
    expect(
      () => db.addAsset(type: assetGold, name: 'x', quantity: 0.004, unit: 'chi', unitPrice: 1),
      throwsArgumentError,
    );
  });
}
