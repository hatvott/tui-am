import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/data/database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('lưu giá vàng theo ngày, ghi đè cùng ngày, cập nhật giá vàng đang giữ (lượng và chỉ)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.addAsset(type: assetGold, name: 'Nhẫn', quantity: 2, unit: 'chi', unitPrice: 1, cost: 20000000);
    await db.addAsset(type: assetGold, name: 'Miếng', quantity: 1, unit: 'luong', unitPrice: 1, cost: 80000000);
    await db.addAsset(type: assetLand, name: 'Đất', quantity: 50, unit: 'm2', unitPrice: 5000000);

    await db.saveGoldPrice(day: DateTime(2026, 12, 14), buyPerLuong: 130000000, sellPerLuong: 134000000, source: 'test');
    await db.saveGoldPrice(day: DateTime(2026, 12, 15), buyPerLuong: 131500000, sellPerLuong: 135500000, source: 'test');
    await db.saveGoldPrice(day: DateTime(2026, 12, 15), buyPerLuong: 131600000, sellPerLuong: 135600000, source: 'test');

    final list = await db.watchGoldPrices().first;
    expect(list.map((g) => g.day), ['2026-12-15', '2026-12-14']);
    expect((await db.latestGoldPrice())!.buy, 131600000);
    final a = await db.select(db.assets).get();
    expect(a.firstWhere((x) => x.unit == 'luong').unitPrice, 131600000);
    expect(a.firstWhere((x) => x.unit == 'chi').unitPrice, 13160000);
    expect(a.firstWhere((x) => x.type == assetLand).unitPrice, 5000000);
    expect(() => db.saveGoldPrice(day: DateTime(2026, 12, 15), buyPerLuong: 0, sellPerLuong: 1), throwsArgumentError);
  });
}
