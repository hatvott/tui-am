import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../core/secure_store.dart';
import 'database.dart';

const _kDbKey = 'db_key';
const _kDeviceId = 'device_id';
const dbFileName = 'tuiam.sqlite';

/// Khoá mã hoá DB đã mất nhưng file DB còn: không tạo khoá mới đè lên.
class DbKeyLostException implements Exception {
  @override
  String toString() => 'DbKeyLostException: khoá DB không còn trên máy';
}

String _randomHex(int bytes) {
  final r = Random.secure();
  return List.generate(bytes, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// Khoá 32 byte ngẫu nhiên (hex), lưu ở kho an toàn, KHÔNG gắn sinh trắc/mã (docs/04).
Future<String> loadOrCreateDbKey(SecureStore store, {required bool dbFileExists}) async {
  final existing = await store.read(_kDbKey);
  if (existing != null && existing.length == 64) return existing;
  if (dbFileExists) throw DbKeyLostException();
  final key = _randomHex(32);
  await store.write(_kDbKey, key);
  return key;
}

Future<String> loadOrCreateDeviceId(SecureStore store) async {
  final existing = await store.read(_kDeviceId);
  if (existing != null) return existing;
  final id = _randomHex(8);
  await store.write(_kDeviceId, id);
  return id;
}

/// Đặt khoá cho kết nối SQLite3 Multiple Ciphers. Phải chạy trước mọi lệnh khác.
/// Ném lỗi nếu bản dựng không có mã hoá (tránh ghi DB trần mà không biết).
void applyDbKey(Database db, String hexKey) {
  final cipher = db.select('PRAGMA cipher;');
  if (cipher.isEmpty) {
    throw StateError('Bản SQLite này không có mã hoá (thiếu hooks sqlite3mc trong pubspec.yaml)');
  }
  db.execute("PRAGMA key = '$hexKey';");
}

// Hàm cấp cao nhất để gửi sang isolate nền được.
void Function(Database) _keySetup(String hexKey) =>
    (db) => applyDbKey(db, hexKey);

/// DB đã mở kèm khoá và đường dẫn (để sao lưu, khôi phục).
class OpenedDb {
  const OpenedDb(this.db, {this.key, this.path});
  final AppDatabase db;
  final String? key;
  final String? path;
}

/// Mở DB thật: file trong thư mục riêng (iOS loại khỏi sao lưu ở AppDelegate).
Future<AppDatabase> openAppDatabase(SecureStore store) async => (await openAppDatabaseFull(store)).db;

Future<OpenedDb> openAppDatabaseFull(SecureStore store) async {
  final deviceId = await loadOrCreateDeviceId(store);
  if (kIsWeb) {
    // Web chỉ để xem thử khi phát triển: không mã hoá, dữ liệu trong IndexedDB.
    final executor = driftDatabase(
      name: 'tuiam',
      web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
    );
    return OpenedDb(AppDatabase(executor, deviceId: deviceId));
  }
  final support = await getApplicationSupportDirectory();
  final dir = Directory(p.join(support.path, 'db'));
  await dir.create(recursive: true);
  final file = File(p.join(dir.path, dbFileName));
  final key = await loadOrCreateDbKey(store, dbFileExists: await file.exists());
  final executor = NativeDatabase.createInBackground(file, setup: _keySetup(key));
  return OpenedDb(
    AppDatabase(executor, deviceId: deviceId),
    key: key,
    path: file.path,
  );
}
