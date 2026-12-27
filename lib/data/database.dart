import 'dart:math';

import 'package:drift/drift.dart';

import '../core/bank_parse.dart';
import '../core/category_suggest.dart';
import '../core/dedupe.dart';
import '../core/notif_intake.dart';
import '../core/note_suggest.dart';
import '../core/search.dart';
import '../core/wealth.dart';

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

/// Khoản chờ xác nhận (bóc từ tin ngân hàng dán vào). Không lưu nguyên văn tin, không lưu số tài khoản.
class Pendings extends Table {
  TextColumn get id => text()();
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))();
  IntColumn get kind => integer()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('paste'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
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
  IntColumn get dayOfMonth =>
      integer().check(const CustomExpression<bool>('day_of_month BETWEEN 1 AND 31'))();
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

// ---- Sổ (Mốc 3) ----

const assetGold = 'gold';
const assetLand = 'land';
const assetOther = 'other';

/// Vàng, đất, tài sản khác. Giá trị = số lượng × giá một đơn vị (người dùng nhập, không lấy giá tự động).
class Assets extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get name => text()();
  RealColumn get quantity => real()();
  TextColumn get unit => text().withDefault(const Constant(''))(); // chi, luong, m2, ''
  IntColumn get unitPrice => integer()();
  IntColumn get cost => integer().withDefault(const Constant(0))(); // tổng tiền mua
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get priceUpdatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get soldAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Lịch sử giá vàng theo ngày (đồng/lượng): mua = giá tiệm mua vào (dùng định giá tài sản), bán = giá tiệm bán ra.
class GoldPrices extends Table {
  TextColumn get day => text()(); // yyyy-MM-dd
  IntColumn get buy => integer()();
  IntColumn get sell => integer()();
  TextColumn get source => text().withDefault(const Constant(''))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {day};
}

/// Sổ tiết kiệm ngân hàng (lãi đơn, trả cuối kỳ).
class Deposits extends Table {
  TextColumn get id => text()();
  TextColumn get bank => text()();
  IntColumn get principal => integer().check(const CustomExpression<bool>('principal > 0'))();
  RealColumn get ratePercent => real()();
  IntColumn get termMonths => integer()();
  DateTimeColumn get startDate => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Vay / cho vay theo người. Không tính vào thu chi tháng.
class Loans extends Table {
  TextColumn get id => text()();
  TextColumn get person => text()();
  BoolColumn get lent => boolean()(); // true = mình cho vay (phải thu), false = mình đi vay (phải trả)
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LoanPayments extends Table {
  TextColumn get id => text()();
  TextColumn get loanId => text().references(Loans, #id)();
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sổ hiếu hỷ: mừng cưới, đám hiếu, đầy tháng, tân gia... đi (given) hoặc nhận.
class Gifts extends Table {
  TextColumn get id => text()();
  TextColumn get person => text()();
  TextColumn get event => text()(); // wedding, funeral, newborn, housewarming, birthday, other
  BoolColumn get given => boolean()();
  IntColumn get amount => integer().check(const CustomExpression<bool>('amount > 0'))();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get transactionId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mục tiêu tiết kiệm; emergency = quỹ khẩn cấp (tối đa 1).
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get target => integer().check(const CustomExpression<bool>('target > 0'))();
  IntColumn get saved => integer().withDefault(const Constant(0))();
  BoolColumn get emergency => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LoanWithRemaining {
  const LoanWithRemaining(this.loan, this.paid);
  final Loan loan;
  final int paid;
  int get remaining => loan.amount - paid;
  double get paidRatio => loan.amount == 0 ? 0 : paid / loan.amount;
}

const String totalBudgetKey = '_total';

/// Mẫu nhanh: khoản hay lặp lại (ghi chú + số tiền + danh mục).
class QuickTemplate {
  const QuickTemplate({
    required this.note,
    required this.amount,
    required this.kind,
    required this.categoryId,
  });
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

@DriftDatabase(
  tables: [
    Categories,
    Transactions,
    AppSettings,
    Recurrings,
    Budgets,
    Pendings,
    Assets,
    Deposits,
    Loans,
    LoanPayments,
    Gifts,
    Goals,
    GoldPrices,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {this.deviceId = 'local'});

  /// Mã máy (ghi vào mỗi giao dịch, dùng khi hợp nhất sau này).
  final String deviceId;

  @override
  int get schemaVersion => 6;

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
      if (from < 4) await m.createTable(pendings);
      if (from < 5) {
        for (final TableInfo t in [assets, deposits, loans, loanPayments, gifts, goals]) {
          await m.createTable(t);
        }
      }
      if (from < 6) await m.createTable(goldPrices);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Stream<List<Category>> watchCategories() =>
      (select(categories)..orderBy([(c) => OrderingTerm.asc(c.sortOrder)])).watch();

  /// Giao dịch chưa xoá trong [from, to), mới nhất trước.
  Stream<List<Transaction>> watchTransactions({DateTime? from, DateTime? to, int? limit}) {
    final q = select(transactions)
      ..where((t) {
        Expression<bool> w = t.deletedAt.isNull();
        if (from != null) w = w & t.occurredAt.isBiggerOrEqualValue(from);
        if (to != null) w = w & t.occurredAt.isSmallerThanValue(to);
        return w;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.createdAt)]);
    if (limit != null) q.limit(limit);
    return q.watch();
  }

  /// Đọc một lần các khoản trong [from, to) (xuất báo cáo).
  Future<List<Transaction>> transactionsBetween(DateTime from, DateTime to) => (select(transactions)
        ..where((t) => t.deletedAt.isNull() & t.occurredAt.isBiggerOrEqualValue(from) & t.occurredAt.isSmallerThanValue(to))
        ..orderBy([(t) => OrderingTerm.asc(t.occurredAt), (t) => OrderingTerm.asc(t.createdAt)]))
      .get();

  Stream<MonthTotals> watchMonthTotals(DateTime month) => _monthTotalsQuery(month).watch().map(_toTotals);

  /// Đọc một lần (không giữ luồng theo dõi).
  Future<MonthTotals> monthTotals(DateTime month) async => _toTotals(await _monthTotalsQuery(month).get());

  JoinedSelectStatement<HasResultSet, dynamic> _monthTotalsQuery(DateTime month) {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final sum = transactions.amount.sum();
    final q = selectOnly(transactions)
      ..addColumns([transactions.kind, sum])
      ..where(
        transactions.deletedAt.isNull() &
            transactions.occurredAt.isBiggerOrEqualValue(from) &
            transactions.occurredAt.isSmallerThanValue(to),
      )
      ..groupBy([transactions.kind]);
    return q;
  }

  MonthTotals _toTotals(List<TypedResult> rows) {
    final sum = transactions.amount.sum();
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
  }

  /// Tổng chi theo danh mục trong tháng, lớn nhất trước.
  Stream<List<CategoryTotal>> watchCategoryTotals(DateTime month, {int kind = kindExpense}) {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final sum = transactions.amount.sum();
    final q = selectOnly(transactions)
      ..addColumns([transactions.categoryId, sum])
      ..where(
        transactions.deletedAt.isNull() &
            transactions.kind.equals(kind) &
            transactions.occurredAt.isBiggerOrEqualValue(from) &
            transactions.occurredAt.isSmallerThanValue(to),
      )
      ..groupBy([transactions.categoryId])
      ..orderBy([OrderingTerm.desc(sum)]);
    return q.watch().map(
      (rows) => [for (final r in rows) CategoryTotal(r.read(transactions.categoryId)!, r.read(sum) ?? 0)],
    );
  }

  /// Thu/chi từng tháng (12 phần tử, tháng 1..12) của [year].
  Stream<List<MonthTotals>> watchYearMonthly(int year) {
    final from = DateTime(year);
    final to = DateTime(year + 1);
    return (select(transactions)..where(
          (t) =>
              t.deletedAt.isNull() &
              t.occurredAt.isBiggerOrEqualValue(from) &
              t.occurredAt.isSmallerThanValue(to),
        ))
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

  Stream<List<Recurring>> watchRecurrings() => (select(
    recurrings,
  )..orderBy([(r) => OrderingTerm.asc(r.dayOfMonth), (r) => OrderingTerm.asc(r.createdAt)])).watch();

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
    await into(recurrings).insert(
      RecurringsCompanion.insert(
        id: id,
        amount: amount,
        kind: kind,
        categoryId: categoryId,
        note: Value(note.trim()),
        dayOfMonth: dayOfMonth,
        startMonthIndex: t.year * 12 + t.month - 1,
        createdAt: t,
      ),
    );
    return id;
  }

  Future<void> deleteRecurring(String id) => (delete(recurrings)..where((r) => r.id.equals(id))).go();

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
          await (update(
            recurrings,
          )..where((x) => x.id.equals(r.id))).write(RecurringsCompanion(lastMonthIndex: Value(last)));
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
    await into(transactions).insert(
      TransactionsCompanion.insert(
        id: id,
        amount: amount,
        kind: kind,
        categoryId: categoryId,
        note: Value(note.trim()),
        occurredAt: occurredAt ?? t,
        createdAt: t,
        updatedAt: t,
        deviceId: deviceId,
      ),
    );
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
    await (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        amount: Value(amount),
        kind: Value(kind),
        categoryId: Value(categoryId),
        note: Value(note.trim()),
        occurredAt: occurredAt == null ? const Value.absent() : Value(occurredAt),
        updatedAt: Value(now ?? DateTime.now()),
      ),
    );
  }

  // ---- Danh mục ----

  Future<String> addCategory({required String name, required int kind, String? icon}) async {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError.value(name, 'name', 'không được rỗng');
    final maxOrder = categories.sortOrder.max();
    final row = await (selectOnly(categories)..addColumns([maxOrder])).getSingle();
    final id = _newId();
    await into(categories).insert(
      CategoriesCompanion.insert(
        id: id,
        name: Value(n),
        kind: kind,
        sortOrder: (row.read(maxOrder) ?? 0) + 1,
        icon: Value(icon),
      ),
    );
    return id;
  }

  Future<void> updateCategory(String id, {String? name, String? icon}) {
    final n = name?.trim();
    if (n != null && n.isEmpty) throw ArgumentError.value(name, 'name', 'không được rỗng');
    return (update(categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(
        name: n == null ? const Value.absent() : Value(n),
        icon: icon == null ? const Value.absent() : Value(icon),
      ),
    );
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
    final rows =
        await (selectOnly(transactions)
              ..addColumns([transactions.categoryId, sum])
              ..where(
                transactions.deletedAt.isNull() &
                    transactions.kind.equals(kindExpense) &
                    transactions.occurredAt.isBiggerOrEqualValue(from) &
                    transactions.occurredAt.isSmallerThanValue(to),
              )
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

  // ---- Sổ: tài sản ----

  Stream<List<Asset>> watchAssets() =>
      (select(assets)
            ..where((a) => a.soldAt.isNull())
            ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
          .watch();

  Future<String> addAsset({
    required String type,
    required String name,
    required double quantity,
    required String unit,
    required int unitPrice,
    int cost = 0,
    String note = '',
    DateTime? now,
  }) async {
    if (name.trim().isEmpty) throw ArgumentError.value(name, 'name');
    if (quantity <= 0 || unitPrice < 0) throw ArgumentError('số lượng/giá không hợp lệ');
    if (type == assetGold) {
      quantity = normalizeGoldQuantity(quantity, unit);
      if (quantity <= 0) throw ArgumentError('số lượng vàng quá nhỏ (nhỏ nhất 0,01 chỉ)');
    }
    final t = now ?? DateTime.now();
    final id = _newId();
    await into(assets).insert(
      AssetsCompanion.insert(
        id: id,
        type: type,
        name: name.trim(),
        quantity: quantity,
        unit: Value(unit),
        unitPrice: unitPrice,
        cost: Value(cost),
        note: Value(note.trim()),
        priceUpdatedAt: t,
        createdAt: t,
      ),
    );
    return id;
  }

  Future<void> updateAsset(
    String id, {
    String? name,
    double? quantity,
    int? unitPrice,
    int? cost,
    String? note,
    DateTime? now,
  }) async {
    if (quantity != null) {
      final a = await (select(assets)..where((x) => x.id.equals(id))).getSingle();
      if (a.type == assetGold) {
        quantity = normalizeGoldQuantity(quantity, a.unit);
        if (quantity <= 0) throw ArgumentError('số lượng vàng quá nhỏ (nhỏ nhất 0,01 chỉ)');
      }
    }
    await (update(assets)..where((a) => a.id.equals(id))).write(
    AssetsCompanion(
      name: name == null ? const Value.absent() : Value(name.trim()),
      quantity: quantity == null ? const Value.absent() : Value(quantity),
      unitPrice: unitPrice == null ? const Value.absent() : Value(unitPrice),
      cost: cost == null ? const Value.absent() : Value(cost),
      note: note == null ? const Value.absent() : Value(note.trim()),
      priceUpdatedAt: unitPrice == null ? const Value.absent() : Value(now ?? DateTime.now()),
    ),
  );
  }

  /// Cập nhật giá vàng một đơn vị cho mọi tài sản vàng cùng đơn vị. Trả số tài sản đã cập nhật.
  Future<int> updateGoldPrice(String unit, int unitPrice, {DateTime? now}) =>
      (update(assets)..where((a) => a.type.equals(assetGold) & a.unit.equals(unit) & a.soldAt.isNull()))
          .write(AssetsCompanion(unitPrice: Value(unitPrice), priceUpdatedAt: Value(now ?? DateTime.now())));

  /// Ghi giá vàng của một ngày (ghi đè nếu đã có), rồi cập nhật giá cho vàng đang giữ theo giá "mua" (đồng/lượng; 1 lượng = 10 chỉ).
  Future<void> saveGoldPrice({
    required DateTime day,
    required int buyPerLuong,
    required int sellPerLuong,
    String source = '',
    DateTime? now,
  }) async {
    if (buyPerLuong <= 0 || sellPerLuong <= 0) throw ArgumentError('giá vàng không hợp lệ');
    final t = now ?? DateTime.now();
    final d = '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    await into(goldPrices).insertOnConflictUpdate(
      GoldPricesCompanion.insert(day: d, buy: buyPerLuong, sell: sellPerLuong, source: Value(source), fetchedAt: t),
    );
    await updateGoldPrice('luong', buyPerLuong, now: t);
    await updateGoldPrice('chi', (buyPerLuong / 10).round(), now: t);
  }

  Stream<List<GoldPrice>> watchGoldPrices({int limit = 90}) =>
      (select(goldPrices)
            ..orderBy([(g) => OrderingTerm.desc(g.day)])
            ..limit(limit))
          .watch();

  Future<GoldPrice?> latestGoldPrice() =>
      (select(goldPrices)
            ..orderBy([(g) => OrderingTerm.desc(g.day)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> removeAsset(String id, {DateTime? now}) => (update(
    assets,
  )..where((a) => a.id.equals(id))).write(AssetsCompanion(soldAt: Value(now ?? DateTime.now())));

  // ---- Sổ: tiết kiệm ngân hàng ----

  Stream<List<Deposit>> watchDeposits() =>
      (select(
            deposits,
          )..orderBy([(d) => OrderingTerm.asc(d.closedAt.isNotNull()), (d) => OrderingTerm.asc(d.startDate)]))
          .watch();

  Future<String> addDeposit({
    required String bank,
    required int principal,
    required double ratePercent,
    required int termMonths,
    required DateTime startDate,
    String note = '',
    DateTime? now,
  }) async {
    if (principal <= 0 || ratePercent < 0 || termMonths <= 0) {
      throw ArgumentError('sổ tiết kiệm không hợp lệ');
    }
    final id = _newId();
    await into(deposits).insert(
      DepositsCompanion.insert(
        id: id,
        bank: bank.trim(),
        principal: principal,
        ratePercent: ratePercent,
        termMonths: termMonths,
        startDate: startDate,
        note: Value(note.trim()),
        createdAt: now ?? DateTime.now(),
      ),
    );
    return id;
  }

  Future<void> closeDeposit(String id, {DateTime? now}) => (update(
    deposits,
  )..where((d) => d.id.equals(id))).write(DepositsCompanion(closedAt: Value(now ?? DateTime.now())));

  Future<void> deleteDeposit(String id) => (delete(deposits)..where((d) => d.id.equals(id))).go();

  // ---- Sổ: vay, cho vay ----

  Stream<List<LoanWithRemaining>> watchLoans() {
    final paid = loanPayments.amount.sum();
    final q = select(loans).join([leftOuterJoin(loanPayments, loanPayments.loanId.equalsExp(loans.id))])
      ..addColumns([paid])
      ..groupBy([loans.id])
      ..orderBy([OrderingTerm.asc(loans.closedAt.isNotNull()), OrderingTerm.desc(loans.date)]);
    return q.watch().map(
      (rows) => [for (final r in rows) LoanWithRemaining(r.readTable(loans), r.read(paid) ?? 0)],
    );
  }

  Stream<List<LoanPayment>> watchLoanPayments(String loanId) =>
      (select(loanPayments)
            ..where((p) => p.loanId.equals(loanId))
            ..orderBy([(p) => OrderingTerm.desc(p.date)]))
          .watch();

  Future<String> addLoan({
    required String person,
    required bool lent,
    required int amount,
    required DateTime date,
    DateTime? dueDate,
    String note = '',
    DateTime? now,
  }) async {
    if (person.trim().isEmpty || amount <= 0) throw ArgumentError('khoản vay không hợp lệ');
    final id = _newId();
    await into(loans).insert(
      LoansCompanion.insert(
        id: id,
        person: person.trim(),
        lent: lent,
        amount: amount,
        date: date,
        dueDate: Value(dueDate),
        note: Value(note.trim()),
        createdAt: now ?? DateTime.now(),
      ),
    );
    return id;
  }

  /// Ghi một lần trả; trả đủ thì đóng khoản vay.
  Future<void> addLoanPayment(String loanId, int amount, {DateTime? date}) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    final d = date ?? DateTime.now();
    await transaction(() async {
      await into(
        loanPayments,
      ).insert(LoanPaymentsCompanion.insert(id: _newId(), loanId: loanId, amount: amount, date: d));
      final loan = await (select(loans)..where((l) => l.id.equals(loanId))).getSingle();
      final sum = loanPayments.amount.sum();
      final row =
          await (selectOnly(loanPayments)
                ..addColumns([sum])
                ..where(loanPayments.loanId.equals(loanId)))
              .getSingle();
      if ((row.read(sum) ?? 0) >= loan.amount && loan.closedAt == null) {
        await (update(loans)..where((l) => l.id.equals(loanId))).write(LoansCompanion(closedAt: Value(d)));
      }
    });
  }

  Future<void> deleteLoan(String id) => transaction(() async {
    await (delete(loanPayments)..where((p) => p.loanId.equals(id))).go();
    await (delete(loans)..where((l) => l.id.equals(id))).go();
  });

  // ---- Sổ: hiếu hỷ ----

  Stream<List<Gift>> watchGifts() => (select(
    gifts,
  )..orderBy([(g) => OrderingTerm.desc(g.date), (g) => OrderingTerm.desc(g.createdAt)])).watch();

  /// [alsoTransaction]: ghi luôn vào thu chi (đi -> chi Hiếu hỷ, nhận -> Thu khác).
  Future<String> addGift({
    required String person,
    required String event,
    required bool given,
    required int amount,
    required DateTime date,
    String note = '',
    bool alsoTransaction = false,
    String? transactionNote, // nhãn tự động theo ngôn ngữ, vd. "Mừng cưới · Lan"
    DateTime? now,
  }) async {
    if (person.trim().isEmpty || amount <= 0) throw ArgumentError('khoản hiếu hỷ không hợp lệ');
    return transaction(() async {
      String? txId;
      if (alsoTransaction) {
        txId = await addTransaction(
          amount: amount,
          kind: given ? kindExpense : kindIncome,
          categoryId: given ? 'seed_gift' : 'seed_otherIn',
          note: (transactionNote ?? '').trim().isEmpty ? person.trim() : transactionNote!.trim(),
          occurredAt: date,
          now: now,
        );
      }
      final id = _newId();
      await into(gifts).insert(
        GiftsCompanion.insert(
          id: id,
          person: person.trim(),
          event: event,
          given: given,
          amount: amount,
          date: date,
          note: Value(note.trim()),
          transactionId: Value(txId),
          createdAt: now ?? DateTime.now(),
        ),
      );
      return id;
    });
  }

  /// Lần gần nhất người này mừng mình (nhận), so tên không dấu, không phân biệt hoa thường.
  Future<Gift?> lastGiftFrom(String person) async {
    final key = foldVi(person);
    if (key.isEmpty) return null;
    final rows =
        await (select(gifts)
              ..where((g) => g.given.equals(false))
              ..orderBy([(g) => OrderingTerm.desc(g.date)]))
            .get();
    return rows.where((g) => foldVi(g.person) == key).firstOrNull;
  }

  Future<void> deleteGift(String id) => transaction(() async {
    final g = await (select(gifts)..where((x) => x.id.equals(id))).getSingleOrNull();
    if (g?.transactionId != null) await softDelete(g!.transactionId!);
    await (delete(gifts)..where((x) => x.id.equals(id))).go();
  });

  // ---- Sổ: mục tiêu, quỹ khẩn cấp ----

  Stream<List<Goal>> watchGoals() => (select(
    goals,
  )..orderBy([(g) => OrderingTerm.desc(g.emergency), (g) => OrderingTerm.asc(g.createdAt)])).watch();

  Future<String> addGoal({
    required String name,
    required int target,
    int saved = 0,
    bool emergency = false,
    DateTime? now,
  }) {
    if (name.trim().isEmpty || target <= 0) throw ArgumentError('mục tiêu không hợp lệ');
    return transaction(() async {
      if (emergency) await update(goals).write(const GoalsCompanion(emergency: Value(false)));
      final id = _newId();
      await into(goals).insert(
        GoalsCompanion.insert(
          id: id,
          name: name.trim(),
          target: target,
          saved: Value(saved),
          emergency: Value(emergency),
          createdAt: now ?? DateTime.now(),
        ),
      );
      return id;
    });
  }

  Future<void> addToGoal(String id, int amount) => customUpdate(
    'UPDATE goals SET saved = MAX(0, saved + ?) WHERE id = ?',
    variables: [Variable.withInt(amount), Variable.withString(id)],
    updates: {goals},
  );

  Future<void> updateGoal(String id, {String? name, int? target}) =>
      (update(goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          target: target == null ? const Value.absent() : Value(target),
        ),
      );

  Future<void> deleteGoal(String id) => (delete(goals)..where((g) => g.id.equals(id))).go();

  /// Chi trung bình mỗi tháng của 3 tháng đủ trước [now], chỉ chia cho số tháng có ghi chép
  /// (người mới dùng 1 tháng thì lấy đúng tháng đó).
  Future<int> avgMonthlyExpense(DateTime now) async {
    var total = 0, months = 0;
    for (var i = 1; i <= 3; i++) {
      final m = DateTime(now.year, now.month - i);
      final t = await monthTotals(m);
      if (t.expense > 0) {
        total += t.expense;
        months++;
      }
    }
    return months == 0 ? 0 : total ~/ months;
  }

  // ---- Chờ xác nhận ----

  Stream<List<Pending>> watchPendings() =>
      (select(pendings)..orderBy([(p) => OrderingTerm.desc(p.occurredAt)])).watch();

  /// Danh mục người dùng đã chọn lần gần nhất cho cùng ghi chú (học theo lựa chọn, trên máy).
  Future<String?> categoryForNote(String note, int kind) async {
    final n = note.trim().toLowerCase();
    if (n.isEmpty) return null;
    final row =
        await (select(transactions)
              ..where((t) => t.deletedAt.isNull() & t.kind.equals(kind) & t.note.lower().equals(n))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return row?.categoryId;
  }

  /// Lịch sử ghi chú gần đây (cùng chiều thu/chi) để gợi ý ghi chú khi nhập nhanh.
  Future<List<NoteHistoryItem>> recentNoteHistory(int kind, {int limit = 300}) async {
    final rows =
        await (select(transactions)
              ..where((t) => t.deletedAt.isNull() & t.kind.equals(kind) & t.note.length.isBiggerThanValue(0))
              ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
              ..limit(limit))
            .get();
    return [
      for (final r in rows)
        NoteHistoryItem(note: r.note, amount: r.amount, categoryId: r.categoryId, occurredAt: r.occurredAt),
    ];
  }

  /// Gợi ý danh mục: đã học từ lựa chọn trước, rồi từ khoá, rồi "Khác".
  Future<String> suggestCategoryId(String note, int kind) async {
    final learned = await categoryForNote(note, kind);
    if (learned != null) return learned;
    final fromWords = learnedCategoryFromHistory(await recentNoteHistory(kind, limit: 500), note);
    if (fromWords != null) return fromWords;
    final code = suggestCategoryCode(note);
    if (code != null) {
      final c = await (select(
        categories,
      )..where((c) => c.code.equals(code) & c.kind.equals(kind))).getSingleOrNull();
      if (c != null) return c.id;
    }
    return kind == kindExpense ? 'seed_other' : 'seed_otherIn';
  }

  /// Thông báo Android từ app ngân hàng đã chọn -> nháp Chờ xác nhận (YC-11). Công tắc tắt hoặc app lạ: bỏ qua, không đọc.
  Future<int> addPendingFromNotification({
    required bool enabled,
    required Set<String> allowedPackages,
    required String packageName,
    required String text,
    DateTime? now,
  }) async {
    if (!shouldReadNotification(
        enabled: enabled, allowedPackages: allowedPackages, packageName: packageName, text: text)) {
      return 0;
    }
    final r = await addPendingsFromText(text, now: now);
    return r.added;
  }

  /// Đọc một hoặc nhiều tin dán vào; tin là giao dịch thì thêm vào Chờ xác nhận.
  /// Bỏ tin trùng (cùng số tiền, chiều, cách khoản đã ghi hoặc đang chờ ≤10 phút).
  /// Cách 10 phút–3 giờ: vẫn vào Chờ xác nhận, tính vào `similar` để báo người dùng tự quyết.
  Future<({int added, int duplicate, int rejected, int similar})> addPendingsFromText(
    String pasted, {
    DateTime? now,
  }) async {
    final t = now ?? DateTime.now();
    var added = 0, dup = 0, rej = 0, similar = 0;
    for (final msg in splitMessages(pasted)) {
      final p = parseBankText(msg);
      if (!isBankTransaction(msg, p)) {
        rej++;
        continue;
      }
      final kind = p.income! ? kindIncome : kindExpense;
      final when = p.time ?? t;
      final txs = await (select(
        transactions,
      )..where((x) => x.deletedAt.isNull() & x.amount.equals(p.amount!) & x.kind.equals(kind))).get();
      final pend = await (select(
        pendings,
      )..where((x) => x.amount.equals(p.amount!) & x.kind.equals(kind))).get();
      if (p.time != null) {
        final level = worstDup(when, [...txs.map((x) => x.occurredAt), ...pend.map((x) => x.occurredAt)]);
        if (level == DupLevel.same) {
          dup++;
          continue;
        }
        if (level == DupLevel.maybe) similar++;
      }
      final note = (p.content ?? '').trim();
      await into(pendings).insert(
        PendingsCompanion.insert(
          id: _newId(),
          amount: p.amount!,
          kind: kind,
          categoryId: await suggestCategoryId(note, kind),
          note: Value(note.length > 120 ? note.substring(0, 120) : note),
          occurredAt: when,
          createdAt: t,
        ),
      );
      added++;
    }
    return (added: added, duplicate: dup, rejected: rej, similar: similar);
  }

  Future<void> updatePending(String id, {String? categoryId, String? note}) =>
      (update(pendings)..where((p) => p.id.equals(id))).write(
        PendingsCompanion(
          categoryId: categoryId == null ? const Value.absent() : Value(categoryId),
          note: note == null ? const Value.absent() : Value(note.trim()),
        ),
      );

  /// Ghi khoản chờ thành giao dịch (giữ thời điểm trong tin) rồi xoá khỏi danh sách chờ.
  Future<String> confirmPending(String id, {DateTime? now}) => transaction(() async {
    final p = await (select(pendings)..where((x) => x.id.equals(id))).getSingle();
    final txId = await addTransaction(
      amount: p.amount,
      kind: p.kind,
      categoryId: p.categoryId,
      note: p.note,
      occurredAt: p.occurredAt,
      now: now,
    );
    await (delete(pendings)..where((x) => x.id.equals(id))).go();
    return txId;
  });

  Future<void> dismissPending(String id) => (delete(pendings)..where((x) => x.id.equals(id))).go();

  /// Hoàn tác Nhận/Bỏ: đưa khoản chờ trở lại; nếu đã ghi giao dịch thì xoá mềm giao dịch đó.
  Future<void> restorePending(Pending p, {String? txId}) => transaction(() async {
    if (txId != null) await softDelete(txId);
    await into(pendings).insertOnConflictUpdate(p);
  });

  // ---- Mẫu nhanh ----

  /// Khoản lặp từ 2 lần trong 90 ngày (cùng ghi chú không phân biệt hoa thường, số tiền, danh mục),
  /// nhiều lần nhất trước, tối đa [limit].
  Future<List<QuickTemplate>> suggestTemplates({DateTime? now, int limit = 8}) async {
    final t = now ?? DateTime.now();
    final rows =
        await (select(transactions)
              ..where(
                (x) =>
                    x.deletedAt.isNull() &
                    x.note.equals('').not() &
                    x.occurredAt.isBiggerOrEqualValue(t.subtract(const Duration(days: 90))),
              )
              ..orderBy([(x) => OrderingTerm.desc(x.occurredAt)]))
            .get();
    final counts = <String, int>{};
    final first = <String, QuickTemplate>{};
    for (final r in rows) {
      final key = '${r.kind}|${r.amount}|${r.categoryId}|${r.note.toLowerCase()}';
      counts[key] = (counts[key] ?? 0) + 1;
      first.putIfAbsent(
        key,
        () => QuickTemplate(note: r.note, amount: r.amount, kind: r.kind, categoryId: r.categoryId),
      );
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

  Future<void> restore(String id, {DateTime? now}) => (update(transactions)..where((t) => t.id.equals(id)))
      .write(TransactionsCompanion(deletedAt: const Value(null), updatedAt: Value(now ?? DateTime.now())));

  /// Danh mục dùng gần nhất cho [kind] (mặc định khi mở Nhập nhanh), null nếu chưa có.
  Future<String?> lastCategoryId(int kind) async {
    final row =
        await (select(transactions)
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

  Stream<String?> watchSetting(String key) =>
      (select(appSettings)..where((s) => s.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  Future<void> setSetting(String key, String value) =>
      into(appSettings).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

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
