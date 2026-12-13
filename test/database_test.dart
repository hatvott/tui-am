import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as s3;
import 'package:tuiam/core/secure_store.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/data/db_open.dart';

AppDatabase memDb() => AppDatabase(NativeDatabase.memory(), deviceId: 'test');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = memDb());
  tearDown(() => db.close());

  test('có sẵn danh mục chi và thu', () async {
    final cats = await db.select(db.categories).get();
    expect(cats.where((c) => c.kind == kindExpense), isNotEmpty);
    expect(cats.where((c) => c.kind == kindIncome), isNotEmpty);
    expect(cats.map((c) => c.id), contains('seed_food'));
  });

  test('thêm giao dịch, tổng tháng thu/chi/còn lại', () async {
    final dec = DateTime(2026, 12, 10, 8);
    await db.addTransaction(amount: 45000, kind: kindExpense, categoryId: 'seed_food', occurredAt: dec);
    await db.addTransaction(amount: 150000, kind: kindExpense, categoryId: 'seed_market', occurredAt: dec);
    await db.addTransaction(amount: 20000000, kind: kindIncome, categoryId: 'seed_salary', occurredAt: dec);
    // tháng khác không tính
    await db.addTransaction(
        amount: 999, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 11, 30, 23, 59));
    await db.addTransaction(
        amount: 777, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2027, 1, 1));
    final t = await db.watchMonthTotals(DateTime(2026, 12)).first;
    expect(t.expense, 195000);
    expect(t.income, 20000000);
    expect(t.balance, 19805000);
  });

  test('tháng trống: tổng bằng 0', () async {
    final t = await db.watchMonthTotals(DateTime(2026, 12)).first;
    expect((t.income, t.expense, t.balance), (0, 0, 0));
  });

  test('xoá mềm loại khỏi danh sách và tổng, hoàn tác đưa lại', () async {
    final id = await db.addTransaction(
        amount: 45000, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 12, 10));
    await db.softDelete(id);
    expect(await db.watchTransactions().first, isEmpty);
    expect((await db.watchMonthTotals(DateTime(2026, 12)).first).expense, 0);
    await db.restore(id);
    expect(await db.watchTransactions().first, hasLength(1));
    expect((await db.watchMonthTotals(DateTime(2026, 12)).first).expense, 45000);
  });

  test('số tiền phải > 0, danh mục phải tồn tại', () async {
    expect(() => db.addTransaction(amount: 0, kind: kindExpense, categoryId: 'seed_food'),
        throwsArgumentError);
    expect(() => db.addTransaction(amount: 5, kind: kindExpense, categoryId: 'khong_co'),
        throwsA(isA<Exception>()));
  });

  test('id là UUID khác nhau, ghi mã máy', () async {
    final a = await db.addTransaction(amount: 1, kind: kindExpense, categoryId: 'seed_food');
    final b = await db.addTransaction(amount: 1, kind: kindExpense, categoryId: 'seed_food');
    expect(a, isNot(b));
    expect(a, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    final row = await (db.select(db.transactions)..where((t) => t.id.equals(a))).getSingle();
    expect(row.deviceId, 'test');
  });

  test('danh mục dùng gần nhất theo loại', () async {
    expect(await db.lastCategoryId(kindExpense), isNull);
    await db.addTransaction(
        amount: 1, kind: kindExpense, categoryId: 'seed_fun', now: DateTime(2026, 12, 1));
    await db.addTransaction(
        amount: 1, kind: kindExpense, categoryId: 'seed_kids', now: DateTime(2026, 12, 2));
    expect(await db.lastCategoryId(kindExpense), 'seed_kids');
    expect(await db.lastCategoryId(kindIncome), isNull);
  });

  test('cài đặt ghi đè theo khoá', () async {
    await db.setSetting('lang', 'vi');
    await db.setSetting('lang', 'en');
    expect(await db.getSetting('lang'), 'en');
    expect(await db.allSettings(), {'lang': 'en'});
  });

  group('mã hoá', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('tuiam_enc'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('DB có khoá: mở bằng SQLite thường hoặc sai khoá đều lỗi, đúng khoá đọc được', () async {
      final file = File('${dir.path}/t.sqlite');
      const key = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
      final enc = AppDatabase(NativeDatabase(file, setup: (d) => applyDbKey(d, key)));
      await enc.addTransaction(amount: 45000, kind: kindExpense, categoryId: 'seed_food');
      await enc.close();

      // đúng khoá: đọc được
      final ok = AppDatabase(NativeDatabase(file, setup: (d) => applyDbKey(d, key)));
      expect(await ok.watchTransactions().first, hasLength(1));
      await ok.close();

      // mở như SQLite thường: phải lỗi
      final plain = s3.sqlite3.open(file.path);
      expect(() => plain.select('SELECT * FROM transactions'), throwsA(isA<s3.SqliteException>()));
      plain.close();

      // sai khoá: phải lỗi
      final wrong = AppDatabase(NativeDatabase(file,
          setup: (d) => applyDbKey(d, 'f' * 64)));
      await expectLater(wrong.watchTransactions().first, throwsA(anything));
      await wrong.close();

      // nội dung tệp không chứa chữ rõ của lược đồ
      final bytes = file.readAsBytesSync();
      expect(String.fromCharCodes(bytes).contains('transactions'), isFalse);
      expect(String.fromCharCodes(bytes).contains('SQLite format 3'), isFalse);
    });
  });

  group('khoá DB', () {
    test('sinh khoá 32 byte một lần, lần sau dùng lại', () async {
      final store = MemorySecureStore();
      final k1 = await loadOrCreateDbKey(store, dbFileExists: false);
      expect(k1, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(await loadOrCreateDbKey(store, dbFileExists: true), k1);
    });
    test('mất khoá mà DB còn: báo lỗi, không tạo khoá mới', () async {
      final store = MemorySecureStore();
      await expectLater(loadOrCreateDbKey(store, dbFileExists: true), throwsA(isA<DbKeyLostException>()));
      expect(store.data, isEmpty);
    });
  });

  group('thống kê', () {
    test('chi theo danh mục và thu/chi 12 tháng, bỏ giao dịch đã xoá', () async {
      final d = memDb();
      await d.addTransaction(amount: 100000, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 3, 5));
      await d.addTransaction(amount: 50000, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 3, 9));
      await d.addTransaction(amount: 300000, kind: kindExpense, categoryId: 'seed_bills', occurredAt: DateTime(2026, 3, 10));
      await d.addTransaction(amount: 9000000, kind: kindIncome, categoryId: 'seed_salary', occurredAt: DateTime(2026, 3, 1));
      await d.addTransaction(amount: 70000, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 4, 2));
      final gone = await d.addTransaction(amount: 999, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 3, 11));
      await d.softDelete(gone);

      final cat = await d.watchCategoryTotals(DateTime(2026, 3)).first;
      expect(cat.map((e) => (e.categoryId, e.total)).toList(),
          [('seed_bills', 300000), ('seed_food', 150000)]);

      final year = await d.watchYearMonthly(2026).first;
      expect(year, hasLength(12));
      expect(year[2].income, 9000000);
      expect(year[2].expense, 450000);
      expect(year[3].expense, 70000);
      expect(year[0].balance, 0);
      await d.close();
    });
  });

  group('định kỳ', () {
    test('sinh đủ các tháng đến hạn, không sinh trùng, ngày 31 lùi về cuối tháng', () async {
      final d = memDb();
      await d.addRecurring(
          amount: 5000000, kind: kindExpense, categoryId: 'seed_home', dayOfMonth: 31, note: 'tiền nhà',
          now: DateTime(2026, 1, 15));
      // Tháng 1: chưa tới ngày 31
      expect(await d.generateDueRecurrings(now: DateTime(2026, 1, 15)), 0);
      // Mở lại ngày 5/4: đã qua tháng 1, 2, 3 (31/1, 28/2, 31/3); tháng 4 chưa tới 30
      expect(await d.generateDueRecurrings(now: DateTime(2026, 4, 5)), 3);
      final rows = await d.select(d.transactions).get();
      expect(rows.map((e) => e.occurredAt.day).toSet(), {31, 28});
      expect(rows.where((e) => e.occurredAt.month == 2).single.occurredAt.day, 28);
      // Chạy lại cùng ngày: không trùng
      expect(await d.generateDueRecurrings(now: DateTime(2026, 4, 5)), 0);
      // Tới 30/4: sinh tháng 4
      expect(await d.generateDueRecurrings(now: DateTime(2026, 4, 30)), 1);
      expect(await d.select(d.transactions).get(), hasLength(4));
      await d.close();
    });
  });
}
