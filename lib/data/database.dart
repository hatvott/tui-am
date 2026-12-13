import 'dart:math';

import 'package:drift/drift.dart';

part 'database.g.dart';

/// 0 = chi, 1 = thu.
const int kindExpense = 0;
const int kindIncome = 1;

class Categories extends Table {
  TextColumn get id => text()();
  // Mã danh mục có sẵn (dịch theo ngôn ngữ). Null nếu người dùng tự tạo.
  TextColumn get code => text().nullable()();
  TextColumn get name => text().nullable()();
  IntColumn get kind => integer()();
  IntColumn get sortOrder => integer()();
  // Khoá biểu tượng (core/labels.dart); null = suy từ code.
  TextColumn get icon => text().nullable()();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hạn mức chi mỗi tháng: categoryId = [totalBudgetKey] là hạn mức tổng.
class Budgets extends Table {
  TextColumn get categoryId => text()();
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))();

  @override
  Set<Column> get primaryKey => {categoryId};
}

class Transactions extends Table {
  // UUID, để hợp nhất giữa các máy sau này mà không đổi lược đồ (docs/10).
  TextColumn get id => text()();
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))(); // đồng
  IntColumn get kind => integer()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get deviceId => text()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Khoản thu/chi lặp hàng tháng (lương, tiền nhà, học phí...).
class Recurrings extends Table {
  TextColumn get id => text()();
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))();
  IntColumn get kind => integer()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  // Ngày trong tháng 1..31; tháng ngắn hơn thì lấy ngày cuối tháng.
  IntColumn get dayOfMonth => integer().check(const CustomExpression<bool>('day_of_month BETWEEN 1 AND 31'))();
  // Tháng đã sinh giao dịch gần nhất, dạng năm*12+(tháng-1); null = chưa lần nào.
  IntColumn get lastMonthIndex => integer().nullable()();
  // Tháng bắt đầu áp dụng (cùng dạng).
  IntColumn get startMonthIndex => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Danh mục có sẵn: (mã, loại, biểu tượng ở giao diện suy từ mã).
const seedCategories = <(String, int)>[
  ('food', kindExpense),
  ('market', kindExpense),
  ('transport', kindExpense),
  ('bills', kindExpense),
  ('home', kindExpense),
  ('kids', kindExpense),
  ('health', kindExpense),
  ('shopping', kindExpense),
  ('fun', kindExpense),
  ('gift', kindExpense),
  ('other', kindExpense),
  ('salary', kindIncome),
  ('bonus', kindIncome),
  ('otherIn', kindIncome),
];

const String totalBudgetKey = '_total';

/// Mẫu nhanh: khoản hay lặp lại (ghi chú + số tiền + danh mục).
class QuickTemplate {
  const QuickTemplate({required this.note, required this.amount, required this.kind, required this.categoryId});
  final String note;
  final int amount;
  final int kind;
  final String categoryId;
}

class MonthTotals {
  const MonthTotals({required this.income, required this.expense});
  final int income;
  final int expense;
  int get balance => income - expense;
}

class CategoryTotal {
  const CategoryTotal(this.categoryId, this.total);
  final String categoryId;
  final int total;
}

@DriftDatabase(tables: [Categories, Transactions, AppSettings, Recurrings, Budgets])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {this.deviceId = 'local'});

  /// Mã máy (ghi vào mỗi giao dịch, dùng khi hợp nhất sau này).
  final String deviceId;

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await batch((b) {
            b.insertAll(categories, [
              for (var i = 0; i < seedCategories.length; i++)
                CategoriesCompanion.insert(
                  id: 'seed_${seedCategories[i].$1}',
                  code: Value(seedCategories[i].$1),
                  kind: seedCategories[i].$2,
                  sortOrder: i,
                ),
            ]);
          });
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(recurrings);
          if (from < 3) {
            await m.addColumn(categories, categories.icon);
            await m.addColumn(categories, categories.hidden);
            await m.createTable(budgets);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Stream<List<Category>> watchCategories() => (select(categories)
        ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
      .watch();

  /// Giao dịch chưa xoá trong [from, to), mới nhất trước.
  Stream<List<Transaction>> watchTransactions({DateTime? from, DateTime? to, int? limit}) {
    final q = select(transactions)
      ..where((t) {
        Expression<bool> w = t.deletedAt.isNull();
        if (from != null) w = w & t.occurredAt.isBiggerOrEqualValue(from);
        if (to != null) w = w & t.occurredAt.isSmallerThanValue(to);
        return w;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    if (limit != null) q.limit(limit);
    return q.watch();
  }

  Stream<MonthTotals> watchMonthTotals(DateTime month) {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final sum = transactions.amount.sum();
    final q = selectOnly(transactions)
      ..addColumns([transactions.kind, sum])
      ..where(transactions.deletedAt.isNull() &
          transactions.occurredAt.isBiggerOrEqualValue(from) &
          transactions.occurredAt.isSmallerThanValue(to))
      ..groupBy([transactions.kind]);
    return q.watch().map((rows) {
      var income = 0, expense = 0;
      for (final r in rows) {
        final v = r.read(sum) ?? 0;
        if (r.read(transactions.kind) == kindIncome) {
          income = v;
        } else {
          expense = v;
        }
      }
      return MonthTotals(income: income, expense: expense);
    });
  }

  /// Tổng chi theo danh mục trong tháng, lớn nhất trước.
  Stream<List<CategoryTotal>> watchCategoryTotals(DateTime month, {int kind = kindExpense}) {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final sum = transactions.amount.sum();
    final q = selectOnly(transactions)
      ..addColumns([transactions.categoryId, sum])
      ..where(transactions.deletedAt.isNull() &
          transactions.kind.equals(kind) &
          transactions.occurredAt.isBiggerOrEqualValue(from) &
          transactions.occurredAt.isSmallerThanValue(to))
      ..groupBy([transactions.categoryId])
      ..orderBy([OrderingTerm.desc(sum)]);
    return q.watch().map((rows) => [
          for (final r in rows)
            CategoryTotal(r.read(transactions.categoryId)!, r.read(sum) ?? 0),
        ]);
  }

  /// Thu/chi từng tháng (12 phần tử, tháng 1..12) của [year].
  Stream<List<MonthTotals>> watchYearMonthly(int year) {
    final from = DateTime(year);
    final to = DateTime(year + 1);
    return (select(transactions)
          ..where((t) =>
              t.deletedAt.isNull() &
              t.occurredAt.isBiggerOrEqualValue(from) &
              t.occurredAt.isSmallerThanValue(to)))
        .watch()
        .map((rows) {
      final inc = List.filled(12, 0), exp = List.filled(12, 0);
      for (final t in rows) {
        final m = t.occurredAt.month - 1;
        if (t.kind == kindIncome) {
          inc[m] += t.amount;
        } else {
          exp[m] += t.amount;
        }
      }
      return [for (var i = 0; i < 12; i++) MonthTotals(income: inc[i], expense: exp[i])];
    });
  }

  Stream<List<Recurring>> watchRecurrings() => (select(recurrings)
        ..orderBy([(r) => OrderingTerm.asc(r.dayOfMonth), (r) => OrderingTerm.asc(r.createdAt)]))
      .watch();

  Future<String> addRecurring({
    required int amount,
    required int kind,
    required String categoryId,
    required int dayOfMonth,
    String note = '',
    DateTime? now,
  }) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'phải > 0');
    if (dayOfMonth < 1 || dayOfMonth > 31) throw ArgumentError.value(dayOfMonth, 'dayOfMonth');
    final t = now ?? DateTime.now();
    final id = _newId();
    await into(recurrings).insert(RecurringsCompanion.insert(
      id: id,
      amount: amount,
      kind: kind,
      categoryId: categoryId,
      note: Value(note.trim()),
      dayOfMonth: dayOfMonth,
      startMonthIndex: t.year * 12 + t.month - 1,
      createdAt: t,
    ));
    return id;
  }

  Future<void> deleteRecurring(String id) =>
      (delete(recurrings)..where((r) => r.id.equals(id))).go();

  /// Sinh giao dịch cho mọi tháng đã đến hạn (từ tháng bắt đầu đến [now]); mỗi tháng đúng 1 lần.
  /// Trả về số giao dịch đã tạo. Chạy khi mở app, không cần dịch vụ nền.
  Future<int> generateDueRecurrings({DateTime? now}) async {
    final t = now ?? DateTime.now();
    final nowIdx = t.year * 12 + t.month - 1;
    var created = 0;
    await transaction(() async {
      final rows = await (select(recurrings)..where((r) => r.active.equals(true))).get();
      for (final r in rows) {
        var idx = (r.lastMonthIndex ?? r.startMonthIndex - 1) + 1;
        if (idx < r.startMonthIndex) idx = r.startMonthIndex;
        var last = r.lastMonthIndex;
        for (; idx <= nowIdx; idx++) {
          final y = idx ~/ 12, m = idx % 12 + 1;
          final dim = DateTime(y, m + 1, 0).day;
          final day = r.dayOfMonth > dim ? dim : r.dayOfMonth;
          final when = DateTime(y, m, day);
          // Tháng hiện tại: chỉ sinh khi đã tới ngày.
          if (idx == nowIdx && when.isAfter(DateTime(t.year, t.month, t.day))) break;
          await addTransaction(
            amount: r.amount,
            kind: r.kind,
            categoryId: r.categoryId,
            note: r.note,
            occurredAt: when,
            now: t,
          );
          last = idx;
          created++;
        }
        if (last != r.lastMonthIndex) {
          await (update(recurrings)..where((x) => x.id.equals(r.id)))
              .write(RecurringsCompanion(lastMonthIndex: Value(last)));
        }
      }
    });
    return created;
  }

  Future<String> addTransaction({
    required int amount,
    required int kind,
    required String categoryId,
    String note = '',
    DateTime? occurredAt,
    DateTime? now,
  }) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'phải > 0');
    final t = now ?? DateTime.now();
    final id = _newId();
    await into(transactions).insert(TransactionsCompanion.insert(
      id: id,
      amount: amount,
      kind: kind,
      categoryId: categoryId,
      note: Value(note.trim()),
      occurredAt: occurredAt ?? t,
      createdAt: t,
      updatedAt: t,
      deviceId: deviceId,
    ));
    return id;
  }

  Future<void> updateTransaction(
    String id, {
    required int amount,
    required int kind,
    required String categoryId,
    String note = '',
    DateTime? occurredAt,
    DateTime? now,
  }) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'phải > 0');
    await (update(transactions)..where((t) => t.id.equals(id))).write(TransactionsCompanion(
      amount: Value(amount),
      kind: Value(kind),
      categoryId: Value(categoryId),
      note: Value(note.trim()),
      occurredAt: occurredAt == null ? const Value.absent() : Value(occurredAt),
      updatedAt: Value(now ?? DateTime.now()),
    ));
  }

  // ---- Danh mục ----

  Future<String> addCategory({required String name, required int kind, String? icon}) async {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError.value(name, 'name', 'không được rỗng');
    final maxOrder = categories.sortOrder.max();
    final row = await (selectOnly(categories)..addColumns([maxOrder])).getSingle();
    final id = _newId();
    await into(categories).insert(CategoriesCompanion.insert(
      id: id,
      name: Value(n),
      kind: kind,
      sortOrder: (row.read(maxOrder) ?? 0) + 1,
      icon: Value(icon),
    ));
    return id;
  }

  Future<void> updateCategory(String id, {String? name, String? icon}) {
    final n = name?.trim();
    if (n != null && n.isEmpty) throw ArgumentError.value(name, 'name', 'không được rỗng');
    return (update(categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
      name: n == null ? const Value.absent() : Value(n),
      icon: icon == null ? const Value.absent() : Value(icon),
    ));
  }

  Future<void> setCategoryHidden(String id, bool hidden) =>
      (update(categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(hidden: Value(hidden)));

  // ---- Ngân sách ----

  /// categoryId (hoặc [totalBudgetKey]) -> hạn mức tháng.
  Stream<Map<String, int>> watchBudgets() =>
      select(budgets).watch().map((rows) => {for (final r in rows) r.categoryId: r.amount});

  /// [categoryId] null = hạn mức tổng. amount <= 0 là bỏ hạn mức.
  Future<void> setBudget(String? categoryId, int amount) {
    final key = categoryId ?? totalBudgetKey;
    if (amount <= 0) return (delete(budgets)..where((b) => b.categoryId.equals(key))).go();
    return into(budgets).insertOnConflictUpdate(BudgetsCompanion.insert(categoryId: key, amount: amount));
  }

  /// Gợi ý hạn mức: trung bình chi 3 tháng đủ trước [now], làm tròn lên 100.000đ.
  /// Có thêm [totalBudgetKey] = tổng các nhóm.
  Future<Map<String, int>> suggestBudgets(DateTime now) async {
    final from = DateTime(now.year, now.month - 3);
    final to = DateTime(now.year, now.month);
    final sum = transactions.amount.sum();
    final rows = await (selectOnly(transactions)
          ..addColumns([transactions.categoryId, sum])
          ..where(transactions.deletedAt.isNull() &
              transactions.kind.equals(kindExpense) &
              transactions.occurredAt.isBiggerOrEqualValue(from) &
              transactions.occurredAt.isSmallerThanValue(to))
          ..groupBy([transactions.categoryId]))
        .get();
    int roundUp(int v) => ((v + 99999) ~/ 100000) * 100000;
    final out = <String, int>{};
    var total = 0;
    for (final r in rows) {
      final avg = (r.read(sum) ?? 0) ~/ 3;
      if (avg <= 0) continue;
      out[r.read(transactions.categoryId)!] = roundUp(avg);
      total += avg;
    }
    if (total > 0) out[totalBudgetKey] = roundUp(total);
    return out;
  }

  // ---- Mẫu nhanh ----

  /// Khoản lặp từ 2 lần trong 90 ngày (cùng ghi chú không phân biệt hoa thường, số tiền, danh mục),
  /// nhiều lần nhất trước, tối đa [limit].
  Future<List<QuickTemplate>> suggestTemplates({DateTime? now, int limit = 8}) async {
    final t = now ?? DateTime.now();
    final rows = await (select(transactions)
          ..where((x) =>
              x.deletedAt.isNull() &
              x.note.equals('').not() &
              x.occurredAt.isBiggerOrEqualValue(t.subtract(const Duration(days: 90))))
          ..orderBy([(x) => OrderingTerm.desc(x.occurredAt)]))
        .get();
    final counts = <String, int>{};
    final first = <String, QuickTemplate>{};
    for (final r in rows) {
      final key = '${r.kind}|${r.amount}|${r.categoryId}|${r.note.toLowerCase()}';
      counts[key] = (counts[key] ?? 0) + 1;
      first.putIfAbsent(key, () => QuickTemplate(
          note: r.note,
          amount: r.amount,
          kind: r.kind,
          categoryId: r.categoryId));
    }
    final keys = counts.keys.where((k) => counts[k]! >= 2).toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return [for (final k in keys.take(limit)) first[k]!];
  }

  Future<void> softDelete(String id, {DateTime? now}) =>
      (update(transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          deletedAt: Value(now ?? DateTime.now()),
          updatedAt: Value(now ?? DateTime.now()),
        ),
      );

  Future<void> restore(String id, {DateTime? now}) =>
      (update(transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now ?? DateTime.now()),
        ),
      );

  /// Danh mục dùng gần nhất cho [kind] (mặc định khi mở Nhập nhanh), null nếu chưa có.
  Future<String?> lastCategoryId(int kind) async {
    final row = await (select(transactions)
          ..where((t) => t.kind.equals(kind) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    return row?.categoryId;
  }

  Future<String?> getSetting(String key) async {
    final row = await (select(appSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) => into(appSettings)
      .insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

  Future<Map<String, String>> allSettings() async {
    final rows = await select(appSettings).get();
    return {for (final r in rows) r.key: r.value};
  }
}

final _rng = Random.secure();

String _newId() {
  // UUID v4 không cần gói ngoài.
  final b = List<int>.generate(16, (_) => _rng.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String h(int i) => b[i].toRadixString(16).padLeft(2, '0');
  return '${h(0)}${h(1)}${h(2)}${h(3)}-${h(4)}${h(5)}-${h(6)}${h(7)}-${h(8)}${h(9)}-'
      '${h(10)}${h(11)}${h(12)}${h(13)}${h(14)}${h(15)}';
}
