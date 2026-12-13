import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as s3;
import 'package:tuiam/core/budget.dart';
import 'package:tuiam/core/search.dart';
import 'package:tuiam/core/schedule.dart';
import 'package:tuiam/core/labels.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tuiam/data/database.dart';

AppDatabase memDb() => AppDatabase(NativeDatabase.memory(), deviceId: 'test');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = memDb());
  tearDown(() => db.close());

  group('sửa giao dịch', () {
    test('đổi số tiền, loại, danh mục, ghi chú, ngày; cập nhật updatedAt', () async {
      final id = await db.addTransaction(
          amount: 45000, kind: kindExpense, categoryId: 'seed_food', note: 'cà phê',
          occurredAt: DateTime(2026, 12, 10, 8), now: DateTime(2026, 12, 10, 8));
      await db.updateTransaction(id,
          amount: 50000, kind: kindExpense, categoryId: 'seed_market', note: ' chợ ',
          occurredAt: DateTime(2026, 12, 9, 12), now: DateTime(2026, 12, 11));
      final r = await (db.select(db.transactions)..where((t) => t.id.equals(id))).getSingle();
      expect((r.amount, r.categoryId, r.note), (50000, 'seed_market', 'chợ'));
      expect(r.occurredAt, DateTime(2026, 12, 9, 12));
      expect(r.updatedAt, DateTime(2026, 12, 11));
      expect(r.createdAt, DateTime(2026, 12, 10, 8));
    });
    test('số tiền 0 bị từ chối', () async {
      final id = await db.addTransaction(amount: 1, kind: kindExpense, categoryId: 'seed_food');
      expect(() => db.updateTransaction(id, amount: 0, kind: kindExpense, categoryId: 'seed_food'),
          throwsArgumentError);
    });
  });

  group('danh mục', () {
    test('thêm danh mục riêng có biểu tượng, nằm cuối loại; đổi tên; ẩn', () async {
      final id = await db.addCategory(name: ' Cà phê ', kind: kindExpense, icon: 'coffee');
      var c = await (db.select(db.categories)..where((x) => x.id.equals(id))).getSingle();
      expect((c.name, c.code, c.icon, c.hidden), ('Cà phê', null, 'coffee', false));
      final maxOrder = (await db.select(db.categories).get()).map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b);
      expect(c.sortOrder, maxOrder);
      await db.updateCategory(id, name: 'Cà phê sáng', icon: 'food');
      await db.setCategoryHidden(id, true);
      c = await (db.select(db.categories)..where((x) => x.id.equals(id))).getSingle();
      expect((c.name, c.icon, c.hidden), ('Cà phê sáng', 'food', true));
    });
    test('tên rỗng bị từ chối', () async {
      expect(() => db.addCategory(name: '  ', kind: kindExpense), throwsArgumentError);
    });
  });

  group('ngân sách', () {
    test('đặt hạn mức tổng và theo nhóm, 0 là bỏ', () async {
      await db.setBudget(null, 15000000);
      await db.setBudget('seed_food', 5000000);
      await db.setBudget('seed_kids', 4000000);
      var m = await db.watchBudgets().first;
      expect(m, {totalBudgetKey: 15000000, 'seed_food': 5000000, 'seed_kids': 4000000});
      await db.setBudget('seed_kids', 0);
      m = await db.watchBudgets().first;
      expect(m.containsKey('seed_kids'), isFalse);
    });
    test('gợi ý hạn mức = trung bình chi 3 tháng đủ trước, làm tròn lên 100.000đ', () async {
      // tháng 9, 10, 11 chi ăn uống 4,1tr 4,5tr 3,9tr -> TB 4,166tr -> 4,2tr
      for (final (m, v) in [(9, 4100000), (10, 4500000), (11, 3900000)]) {
        await db.addTransaction(amount: v, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, m, 5));
      }
      // tháng 12 (đang dở) không tính
      await db.addTransaction(amount: 9000000, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 12, 2));
      final s = await db.suggestBudgets(DateTime(2026, 12, 13));
      expect(s['seed_food'], 4200000);
      expect(s[totalBudgetKey], 4200000);
    });
  });

  group('mẫu nhanh', () {
    test('lấy khoản lặp từ 2 lần trong 90 ngày, nhiều nhất trước', () async {
      final now = DateTime(2026, 12, 13);
      Future<void> add(int a, String cat, String note, int day) => db.addTransaction(
          amount: a, kind: kindExpense, categoryId: cat, note: note, occurredAt: DateTime(2026, 12, day), now: DateTime(2026, 12, day));
      await add(45000, 'seed_food', 'cà phê', 1);
      await add(45000, 'seed_food', 'Cà phê', 2);
      await add(45000, 'seed_food', 'cà phê', 3);
      await add(80000, 'seed_transport', 'xăng', 4);
      await add(80000, 'seed_transport', 'xăng', 8);
      await add(123000, 'seed_fun', 'phim', 5); // 1 lần: không lấy
      final old = await db.addTransaction(amount: 35000, kind: kindExpense, categoryId: 'seed_food', note: 'ăn sáng', occurredAt: DateTime(2026, 8, 1));
      await db.addTransaction(amount: 35000, kind: kindExpense, categoryId: 'seed_food', note: 'ăn sáng', occurredAt: DateTime(2026, 8, 2));
      expect(old, isNotEmpty);
      final t = await db.suggestTemplates(now: now);
      expect(t.map((e) => (e.note, e.amount)).toList(), [('cà phê', 45000), ('xăng', 80000)]);
      expect(t.first.categoryId, 'seed_food');
    });
  });

  group('tìm và bỏ dấu', () {
    test('foldVi bỏ dấu, chữ thường, đ -> d', () {
      expect(foldVi('Cà Phê Đá'), 'ca phe da');
      expect(foldVi('Hiếu hỷ'), 'hieu hy');
    });
    test('matchesQuery tìm theo ghi chú hoặc tên danh mục, không dấu', () {
      expect(matchesQuery('ca phe', note: 'Cà phê sữa', categoryName: 'Ăn uống'), isTrue);
      expect(matchesQuery('an uong', note: '', categoryName: 'Ăn uống'), isTrue);
      expect(matchesQuery('45', note: 'x', categoryName: 'y', amount: 45000), isTrue);
      expect(matchesQuery('xang', note: 'cà phê', categoryName: 'Ăn uống'), isFalse);
      expect(matchesQuery('  ', note: 'a', categoryName: 'b'), isTrue);
    });
  });

  group('ngân sách tháng', () {
    test('còn được chi và mỗi ngày (tính cả hôm nay)', () {
      final s = BudgetStatus.of(limit: 15000000, spent: 6245000, today: DateTime(2026, 12, 13));
      expect(s.remaining, 8755000);
      // 13..31 = 19 ngày; 8.755.000/19 = 460.789 -> làm tròn xuống 1.000đ
      expect(s.daysLeft, 19);
      expect(s.perDay, 460000);
      expect(s.ratio, closeTo(0.4163, 0.0001));
      expect(s.level, BudgetLevel.ok);
    });
    test('mức cảnh báo 80% và vượt', () {
      expect(BudgetStatus.of(limit: 100, spent: 80, today: DateTime(2026, 12, 1)).level, BudgetLevel.near);
      final over = BudgetStatus.of(limit: 100, spent: 130, today: DateTime(2026, 12, 1));
      expect(over.level, BudgetLevel.over);
      expect(over.remaining, -30);
      expect(over.perDay, 0);
    });
  });

  test('nâng cấp từ v2 lên v3 giữ dữ liệu, thêm cột danh mục và bảng ngân sách', () async {
    final dir = Directory.systemTemp.createTempSync('tuiam_mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final f = File('${dir.path}/v2.sqlite');
    final raw = s3.sqlite3.open(f.path);
    raw.execute('''
      CREATE TABLE categories (id TEXT NOT NULL, code TEXT NULL, name TEXT NULL, kind INTEGER NOT NULL, sort_order INTEGER NOT NULL, PRIMARY KEY (id));
      CREATE TABLE transactions (id TEXT NOT NULL, amount INTEGER NOT NULL CHECK (amount > 0), kind INTEGER NOT NULL,
        category_id TEXT NOT NULL REFERENCES categories (id), note TEXT NOT NULL DEFAULT '', occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, device_id TEXT NOT NULL, deleted_at INTEGER NULL, PRIMARY KEY (id));
      CREATE TABLE app_settings ("key" TEXT NOT NULL, value TEXT NOT NULL, PRIMARY KEY ("key"));
      CREATE TABLE recurrings (id TEXT NOT NULL, amount INTEGER NOT NULL CHECK (amount > 0), kind INTEGER NOT NULL,
        category_id TEXT NOT NULL REFERENCES categories (id), note TEXT NOT NULL DEFAULT '', day_of_month INTEGER NOT NULL,
        last_month_index INTEGER NULL, start_month_index INTEGER NOT NULL, active INTEGER NOT NULL DEFAULT 1, created_at INTEGER NOT NULL, PRIMARY KEY (id));
      INSERT INTO categories VALUES ('seed_food','food',NULL,0,0);
      INSERT INTO transactions VALUES ('t1',45000,0,'seed_food','cà phê',1765000000,1765000000,1765000000,'x',NULL);
      PRAGMA user_version = 2;
    ''');
    raw.close();
    final d = AppDatabase(NativeDatabase(f));
    final cats = await d.select(d.categories).get();
    expect(cats.single.hidden, isFalse);
    expect(await d.select(d.transactions).get(), hasLength(1));
    await d.setBudget('seed_food', 100000);
    expect(await d.watchBudgets().first, {'seed_food': 100000});
    await d.close();
  });

  group('định kỳ sắp đến hạn', () {
    Recurring r({int day = 5, int? last, int start = 2026 * 12 + 0, bool active = true}) => Recurring(
        id: 'r', amount: 1, kind: kindExpense, categoryId: 'seed_bills', note: '', dayOfMonth: day,
        lastMonthIndex: last, startMonthIndex: start, active: active, createdAt: DateTime(2026));
    test('chưa tới ngày trong tháng thì là tháng này', () {
      expect(nextDue(r(day: 20, last: 2026 * 12 + 10), DateTime(2026, 12, 13)), DateTime(2026, 12, 20));
    });
    test('đã sinh tháng này thì sang tháng sau, ngày 31 lùi về cuối tháng', () {
      expect(nextDue(r(day: 31, last: 2026 * 12 + 11), DateTime(2026, 12, 31)), DateTime(2027, 1, 31));
      expect(nextDue(r(day: 31, last: 2027 * 12 + 0), DateTime(2027, 2, 1)), DateTime(2027, 2, 28));
    });
    test('đã qua ngày tháng này mà chưa sinh: hạn kế là tháng sau; tắt thì null', () {
      expect(nextDue(r(day: 5, last: 2026 * 12 + 10), DateTime(2026, 12, 13)), DateTime(2027, 1, 5));
      expect(nextDue(r(active: false), DateTime(2026, 12, 13)), isNull);
    });
  });

  test('nhãn ngày tiếng Việt', () async {
    await initializeDateFormatting('vi');
    expect(dayTitle('vi', DateTime(2026, 12, 12), now: DateTime(2026, 12, 13)), 'Thứ Bảy 12/12');
    expect(dayTitle('vi', DateTime(2025, 12, 14), now: DateTime(2026, 12, 13)), 'Chủ Nhật 14/12/2025');
  });
}
