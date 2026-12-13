import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as s3;
import 'package:tuiam/data/backup.dart';
import 'package:tuiam/data/database.dart';
import 'package:tuiam/data/db_open.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('tuiam_bk'));
  tearDown(() => dir.deleteSync(recursive: true));

  const keyA = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
  const keyB = 'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210';

  test('sao lưu máy A bằng mật khẩu, khôi phục sang máy B (khoá khác), dữ liệu đủ', () async {
    final a = AppDatabase(NativeDatabase(File('${dir.path}/a.sqlite'), setup: (d) => applyDbKey(d, keyA)));
    await a.addTransaction(
      amount: 45000,
      kind: kindExpense,
      categoryId: 'seed_food',
      note: "cà phê 'đá'",
      occurredAt: DateTime(2026, 12, 10, 8),
    );
    await a.setBudget(null, 15000000);
    await a.addGift(
      person: 'Lan',
      event: 'wedding',
      given: false,
      amount: 500000,
      date: DateTime(2025, 5, 1),
    );
    final bk = '${dir.path}/${backupFileName(DateTime(2026, 12, 13, 21, 5))}';
    expect(bk.endsWith('TuiAm_saoluu_20261213_2105.tuiam'), isTrue);
    await createBackup(a, outPath: bk, deviceKey: keyA, password: "mk'123456");
    await a.close();

    // Không mở được bằng SQLite thường, bằng khoá máy A, hay sai mật khẩu
    final plain = s3.sqlite3.open(bk);
    expect(() => plain.select('SELECT * FROM transactions'), throwsA(isA<s3.SqliteException>()));
    plain.close();
    expect(() => inspectBackup(bk, keyA), throwsA(isA<BackupException>()));
    expect(
      () => inspectBackup(bk, 'sai mat khau'),
      throwsA(isA<BackupException>().having((e) => e.reason, 'reason', 'wrongPassword')),
    );

    final info = inspectBackup(bk, "mk'123456");
    expect(info.transactions, 1);
    expect(info.schemaVersion, 5);

    // Máy B: DB riêng đã có dữ liệu khác, khôi phục đè
    final bPath = '${dir.path}/b.sqlite';
    final b0 = AppDatabase(NativeDatabase(File(bPath), setup: (d) => applyDbKey(d, keyB)));
    await b0.addTransaction(amount: 1, kind: kindExpense, categoryId: 'seed_fun');
    await b0.close();
    await stageRestore(bk, "mk'123456", stagingPath: '${dir.path}/staging.sqlite', deviceKey: keyB);
    await replaceDatabaseFile(bPath, '${dir.path}/staging.sqlite');
    expect(File('$bPath.truoc_khoi_phuc').existsSync(), isTrue);

    final b = AppDatabase(NativeDatabase(File(bPath), setup: (d) => applyDbKey(d, keyB)));
    final tx = await b.watchTransactions().first;
    expect((tx.single.amount, tx.single.note), (45000, "cà phê 'đá'"));
    expect(await b.watchBudgets().first, {totalBudgetKey: 15000000});
    expect((await b.watchGifts().first).single.person, 'Lan');
    await b.close();
  });

  test('mật khẩu ngắn bị từ chối; tệp không phải sao lưu Túi Ấm báo notBackup', () async {
    final a = AppDatabase(NativeDatabase(File('${dir.path}/a.sqlite'), setup: (d) => applyDbKey(d, keyA)));
    expect(
      () => createBackup(a, outPath: '${dir.path}/x.tuiam', deviceKey: keyA, password: '123'),
      throwsArgumentError,
    );
    await a.close();
    final other = s3.sqlite3.open('${dir.path}/other.sqlite');
    other.execute("PRAGMA key = 'matkhau1';");
    other.execute('CREATE TABLE notes(x)');
    other.close();
    expect(
      () => inspectBackup('${dir.path}/other.sqlite', 'matkhau1'),
      throwsA(isA<BackupException>().having((e) => e.reason, 'reason', 'notBackup')),
    );
  });
}
