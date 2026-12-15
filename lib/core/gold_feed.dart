import 'dart:convert';
import 'dart:io';

import '../data/database.dart';

/// Tự cập nhật giá vàng SJC (đồng/lượng) từ VNAppMob. Nguồn bên thứ ba, xem docs/12_nguon_gia_vang.md.
/// Chỉ tải bảng giá chung, không gửi dữ liệu nào của người dùng. Mặc định TẮT (setting `gold_auto`).
const goldAutoKey = 'gold_auto';
const goldSourceName = 'SJC (VNAppMob)';
const _base = 'https://vapi.vnappmob.com';

class GoldQuote {
  const GoldQuote({required this.buyPerLuong, required this.sellPerLuong, required this.time});
  final int buyPerLuong;
  final int sellPerLuong;
  final DateTime time;
}

/// Đọc phản hồi `/api/v2/gold/sjc`; trả null nếu thiếu hoặc sai dữ liệu (không bao giờ ném lỗi).
GoldQuote? parseSjcQuote(String body) {
  try {
    final results = (jsonDecode(body) as Map<String, dynamic>)['results'];
    if (results is! List || results.isEmpty) return null;
    final r = results.first as Map<String, dynamic>;
    final buy = double.tryParse('${r['buy_1l']}')?.round();
    final sell = double.tryParse('${r['sell_1l']}')?.round();
    final secs = int.tryParse('${r['datetime']}');
    if (buy == null || sell == null || secs == null || buy <= 0 || sell < buy) return null;
    return GoldQuote(
      buyPerLuong: buy,
      sellPerLuong: sell,
      time: DateTime.fromMillisecondsSinceEpoch(secs * 1000),
    );
  } catch (_) {
    return null;
  }
}

typedef HttpGet = Future<String> Function(Uri uri, {Map<String, String> headers});

Future<String> _realGet(Uri uri, {Map<String, String> headers = const {}}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client.getUrl(uri);
    headers.forEach(req.headers.set);
    final res = await req.close().timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
    return await res.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
}

/// Khoá sống 15 ngày; lưu 10 ngày rồi xin lại để không bị chặn vì gọi dày.
const _keySetting = 'gold_api_key';
const _keyAtSetting = 'gold_api_key_at';
const _keyTtl = Duration(days: 10);

Future<String?> _requestKey(HttpGet get) async {
  final k = jsonDecode(await get(Uri.parse('$_base/api/request_api_key?scope=gold'))) as Map<String, dynamic>;
  final key = k['results'];
  return key is String && key.isNotEmpty ? key : null;
}

/// Tải giá SJC mới nhất. Khoá API được lưu trong máy (khoá công khai của nguồn, không phải bí mật người dùng).
/// Trả null khi lỗi mạng/nguồn.
Future<GoldQuote?> fetchSjcQuote({HttpGet get = _realGet, AppDatabase? db, DateTime? now}) async {
  try {
    final t = now ?? DateTime.now();
    String? key;
    if (db != null) {
      final saved = await db.getSetting(_keySetting);
      final at = DateTime.tryParse(await db.getSetting(_keyAtSetting) ?? '');
      if (saved != null && saved.isNotEmpty && at != null && t.difference(at) < _keyTtl && !t.isBefore(at)) key = saved;
    }
    final fresh = key == null;
    key ??= await _requestKey(get);
    if (key == null) return null;
    if (fresh && db != null) {
      await db.setSetting(_keySetting, key);
      await db.setSetting(_keyAtSetting, t.toIso8601String());
    }
    final body = await get(Uri.parse('$_base/api/v2/gold/sjc'), headers: {'Authorization': 'Bearer $key'});
    return parseSjcQuote(body);
  } catch (_) {
    return null;
  }
}

/// Cập nhật khi công tắc bật và giá đã cũ hơn 1 ngày (lịch theo ngày dương). Trả true nếu có giá mới.
Future<bool> autoUpdateGold(AppDatabase db, {DateTime? now, HttpGet get = _realGet, bool force = false}) async {
  if (await db.getSetting(goldAutoKey) != '1') return false;
  final t = now ?? DateTime.now();
  final last = await db.latestGoldPrice();
  if (!force && last != null && last.fetchedAt.year == t.year && last.fetchedAt.month == t.month && last.fetchedAt.day == t.day) {
    return false;
  }
  final q = await fetchSjcQuote(get: get, db: db, now: t);
  if (q == null) return false;
  await db.saveGoldPrice(
    day: q.time,
    buyPerLuong: q.buyPerLuong,
    sellPerLuong: q.sellPerLuong,
    source: goldSourceName,
    now: t,
  );
  return true;
}
