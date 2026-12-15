import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/gold_feed.dart';
import 'package:tuiam/data/database.dart';

const _ok =
    '{"results":[{"buy_1l":"131500000.0","sell_1l":"135500000.0","datetime":"1797307203"}]}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('đọc phản hồi hợp lệ và từ chối dữ liệu hỏng', () {
    final q = parseSjcQuote(_ok)!;
    expect(q.buyPerLuong, 131500000);
    expect(q.sellPerLuong, 135500000);
    expect(parseSjcQuote('{"results":[]}'), isNull);
    expect(parseSjcQuote('không phải json'), isNull);
    expect(parseSjcQuote('{"results":[{"buy_1l":"0","sell_1l":"1","datetime":"1"}]}'), isNull);
    expect(parseSjcQuote('{"results":[{"buy_1l":"9","sell_1l":"5","datetime":"1"}]}'), isNull);
  });

  test('tự cập nhật: tắt thì không gọi mạng; bật thì lưu; cùng ngày không gọi lại; lỗi mạng thì giữ giá cũ', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var calls = 0;
    Future<String> get(Uri u, {Map<String, String> headers = const {}}) async {
      calls++;
      return u.path.contains('request_api_key') ? '{"results":"abc"}' : _ok;
    }

    final now = DateTime(2026, 12, 15, 9);
    expect(await autoUpdateGold(db, now: now, get: get), isFalse);
    expect(calls, 0);

    await db.setSetting(goldAutoKey, '1');
    expect(await autoUpdateGold(db, now: now, get: get), isTrue);
    expect(calls, 2);
    expect((await db.latestGoldPrice())!.buy, 131500000);

    expect(await autoUpdateGold(db, now: now, get: get), isFalse);
    expect(calls, 2);

    Future<String> fail(Uri u, {Map<String, String> headers = const {}}) async => throw Exception('mất mạng');
    expect(await autoUpdateGold(db, now: DateTime(2026, 12, 16), get: fail), isFalse);
    expect((await db.latestGoldPrice())!.buy, 131500000);
  });

  test('khoá API được lưu và dùng lại 10 ngày, quá hạn thì xin lại', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var keyCalls = 0;
    Future<String> get(Uri u, {Map<String, String> headers = const {}}) async {
      if (u.path.contains('request_api_key')) {
        keyCalls++;
        return '{"results":"abc"}';
      }
      return _ok;
    }

    await fetchSjcQuote(get: get, db: db, now: DateTime(2026, 12, 15));
    await fetchSjcQuote(get: get, db: db, now: DateTime(2026, 12, 20));
    expect(keyCalls, 1);
    await fetchSjcQuote(get: get, db: db, now: DateTime(2026, 12, 26));
    expect(keyCalls, 2);
  });
}
