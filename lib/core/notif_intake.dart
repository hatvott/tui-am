/// Quyết định có đọc một thông báo Android hay không (YC-11).
/// Chỉ đọc khi công tắc bật và thông báo đến từ app ngân hàng người dùng đã chọn.
/// Nội dung thông báo không được lưu ở đây; chỉ giữ tạm trong hàng chờ mã hoá tối đa [notifRetention].
const notifRetention = Duration(hours: 72);

bool shouldReadNotification({
  required bool enabled,
  required Set<String> allowedPackages,
  required String packageName,
  required String text,
}) {
  if (!enabled) return false;
  if (text.trim().isEmpty) return false;
  return allowedPackages.contains(packageName);
}

/// Bản ghi tạm trong hàng chờ: còn hạn khi chưa quá 72 giờ.
bool notifStillKept(DateTime receivedAt, DateTime now) => now.difference(receivedAt) <= notifRetention;
