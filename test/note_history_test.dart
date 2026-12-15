import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/data/database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('recentNoteHistory: chỉ cùng chiều, có ghi chú, chưa xoá, mới trước', () async {
    final db = AppDatabase(NativeDatabase.memory(), deviceId: 'test');
    addTearDown(db.close);
    await db.addTransaction(amount: 25000, kind: kindExpense, categoryId: 'seed_food', note: 'Cà phê', occurredAt: DateTime(2026, 12, 1));
    await db.addTransaction(amount: 30000, kind: kindExpense, categoryId: 'seed_food', note: 'Ăn sáng', occurredAt: DateTime(2026, 12, 5));
    await db.addTransaction(amount: 9000, kind: kindExpense, categoryId: 'seed_food', occurredAt: DateTime(2026, 12, 6));
    await db.addTransaction(amount: 1000000, kind: kindIncome, categoryId: 'seed_salary', note: 'Lương', occurredAt: DateTime(2026, 12, 7));
    final h = await db.recentNoteHistory(kindExpense);
    expect(h.map((e) => e.note), ['Ăn sáng', 'Cà phê']);
    expect(h.first.amount, 30000);
  });
}
