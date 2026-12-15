import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'database.dart';

/// Sao lưu và khôi phục bằng tệp SQLite mã hoá theo mật khẩu người dùng (docs/10 mục 5):
/// VACUUM INTO -> đổi khoá sang mật khẩu (sqlite3mc tự suy khoá + muối từ mật khẩu).
/// Tệp không đọc được nếu thiếu mật khẩu; app không gửi tệp đi đâu, người dùng tự chọn nơi lưu.

const backupExtension = 'tuiam';
const minPasswordLength = 6;

class BackupException implements Exception {
  const BackupException(this.reason);

  /// wrongPassword | notBackup | newerVersion
  final String reason;
  @override
  String toString() => 'BackupException($reason)';
}

String _q(String s) => s.replaceAll("'", "''");

String backupFileName(DateTime now) =>
    'TuiAm_saoluu_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}'
    '_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}.$backupExtension';

/// Ghi bản sao lưu vào [outPath]. [deviceKey]: khoá đang mở DB (null nếu DB không mã hoá, chỉ trong test).
Future<File> createBackup(
  AppDatabase db, {
  required String outPath,
  required String? deviceKey,
  required String password,
}) async {
  if (password.length < minPasswordLength) throw ArgumentError('mật khẩu quá ngắn');
  final out = File(outPath);
  if (await out.exists()) await out.delete();
  await db.customStatement("VACUUM INTO '${_q(outPath)}'");
  final raw = sqlite3.open(outPath);
  try {
    if (deviceKey != null) raw.execute("PRAGMA key = '${_q(deviceKey)}';");
    raw.select('SELECT count(*) FROM sqlite_master'); // kiểm mở được
    raw.execute("PRAGMA rekey = '${_q(password)}';");
  } finally {
    raw.close();
  }
  return out;
}

/// Thông tin trong tệp sao lưu (để hỏi người dùng trước khi ghi đè).
class BackupInfo {
  const BackupInfo({required this.transactions, required this.schemaVersion, this.lastAt});
  final int transactions;
  final int schemaVersion;
  final DateTime? lastAt;
}

Database _openWithPassword(String path, String password) {
  final raw = sqlite3.open(path, mode: OpenMode.readWrite);
  try {
    raw.execute("PRAGMA key = '${_q(password)}';");
    raw.select('SELECT count(*) FROM sqlite_master');
    return raw;
  } on SqliteException {
    raw.close();
    throw const BackupException('wrongPassword');
  }
}

/// Đọc thử tệp bằng mật khẩu: sai mật khẩu, không phải tệp Túi Ấm, hay bản mới hơn app đều báo lỗi.
BackupInfo inspectBackup(String path, String password, {int appSchemaVersion = 6}) {
  final raw = _openWithPassword(path, password);
  try {
    final tables = raw
        .select("SELECT name FROM sqlite_master WHERE type='table'")
        .map((r) => r['name'])
        .toSet();
    if (!tables.contains('transactions') || !tables.contains('categories')) {
      throw const BackupException('notBackup');
    }
    final v = raw.select('PRAGMA user_version').first.values.first as int;
    if (v > appSchemaVersion) throw const BackupException('newerVersion');
    final n = raw.select('SELECT count(*) AS n FROM transactions WHERE deleted_at IS NULL').first['n'] as int;
    final last = raw
        .select('SELECT max(occurred_at) AS m FROM transactions WHERE deleted_at IS NULL')
        .first['m'];
    return BackupInfo(
      transactions: n,
      schemaVersion: v,
      lastAt: last == null ? null : DateTime.fromMillisecondsSinceEpoch((last as int) * 1000),
    );
  } finally {
    raw.close();
  }
}

/// Chuẩn bị tệp khôi phục: chép tệp sao lưu sang [stagingPath], đổi khoá từ mật khẩu sang khoá của máy.
/// Sau đó app đóng DB, thay tệp DB bằng tệp này và mở lại (xem [replaceDatabaseFile]).
Future<void> stageRestore(
  String backupPath,
  String password, {
  required String stagingPath,
  required String? deviceKey,
}) async {
  final staging = File(stagingPath);
  if (await staging.exists()) await staging.delete();
  await File(backupPath).copy(stagingPath);
  final raw = _openWithPassword(stagingPath, password);
  try {
    if (deviceKey != null) {
      raw.execute("PRAGMA rekey = '${_q(deviceKey)}';");
    } else {
      raw.execute("PRAGMA rekey = '';");
    }
  } finally {
    raw.close();
  }
}

/// Thay tệp DB (đã đóng) bằng tệp đã chuẩn bị; giữ bản cũ thành .truoc_khoi_phuc để lỡ tay còn lấy lại.
Future<void> replaceDatabaseFile(String dbPath, String stagingPath) async {
  final db = File(dbPath);
  final keep = File('$dbPath.truoc_khoi_phuc');
  if (await keep.exists()) await keep.delete();
  if (await db.exists()) await db.rename(keep.path);
  for (final suffix in ['-wal', '-shm', '-journal']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) await f.delete();
  }
  await File(stagingPath).rename(dbPath);
}
