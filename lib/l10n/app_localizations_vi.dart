// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppL10nVi extends AppL10n {
  AppL10nVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Túi Ấm';

  @override
  String get tabHome => 'Trang chủ';

  @override
  String get tabTransactions => 'Giao dịch';

  @override
  String get addTransaction => 'Thêm khoản';

  @override
  String get thisMonth => 'Tháng này';

  @override
  String get balanceLeft => 'Còn lại';

  @override
  String get income => 'Thu';

  @override
  String get expense => 'Chi';

  @override
  String get recent => 'Gần đây';

  @override
  String get seeAll => 'Xem tất cả';

  @override
  String get emptyTitle => 'Chưa có khoản nào';

  @override
  String get emptyBody => 'Chạm nút + để ghi khoản đầu tiên.';

  @override
  String get save => 'Lưu';

  @override
  String get saveNeedAmount => 'Gõ số tiền để lưu';

  @override
  String get quickTextHint => 'cà phê 45k';

  @override
  String get quickTextLabel => 'Gõ một câu';

  @override
  String get note => 'Ghi chú';

  @override
  String get today => 'Hôm nay';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String get pickDate => 'Chọn ngày';

  @override
  String get category => 'Danh mục';

  @override
  String get saved => 'Đã lưu';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get deleted => 'Đã xoá';

  @override
  String get close => 'Đóng';

  @override
  String get back => 'Quay lại';

  @override
  String get delete => 'Xoá';

  @override
  String get backspace => 'Xoá số cuối';

  @override
  String get previousMonth => 'Tháng trước';

  @override
  String get nextMonth => 'Tháng sau';

  @override
  String get lockTitle => 'Nhập mã để mở Túi Ấm';

  @override
  String get lockSubtitle => 'Dữ liệu chỉ nằm trên máy này.';

  @override
  String get lockUseBiometric => 'Dùng Face ID hoặc vân tay';

  @override
  String get lockBiometricReason => 'Mở Túi Ấm';

  @override
  String lockWrong(int left) {
    return 'Sai mã. Còn $left lần thử.';
  }

  @override
  String lockBlocked(int seconds) {
    return 'Thử sai nhiều lần. Chờ $seconds giây rồi thử lại.';
  }

  @override
  String get setupTitle => 'Đặt mã 4 số';

  @override
  String get setupSubtitle =>
      'Mã dùng khi không mở được bằng Face ID hoặc vân tay. Nhớ kỹ mã này.';

  @override
  String get setupConfirmTitle => 'Nhập lại mã';

  @override
  String get setupMismatch => 'Hai mã không khớp. Đặt lại nhé.';

  @override
  String get settings => 'Cài đặt';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo máy';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get theme => 'Giao diện';

  @override
  String get themeSystem => 'Theo máy';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get textSize => 'Cỡ chữ';

  @override
  String get textNormal => 'Vừa';

  @override
  String get textLarge => 'Lớn';

  @override
  String get textXLarge => 'Rất lớn';

  @override
  String get privacyNote => 'Dữ liệu được mã hoá và chỉ lưu trên máy này.';

  @override
  String get dbErrorTitle => 'Không mở được dữ liệu';

  @override
  String get dbErrorBody =>
      'Khoá mã hoá của dữ liệu trên máy này không còn. Hãy khôi phục từ file sao lưu.';

  @override
  String get catFood => 'Ăn uống';

  @override
  String get catMarket => 'Đi chợ';

  @override
  String get catTransport => 'Đi lại';

  @override
  String get catBills => 'Điện nước';

  @override
  String get catHome => 'Nhà cửa';

  @override
  String get catKids => 'Con cái';

  @override
  String get catHealth => 'Sức khoẻ';

  @override
  String get catShopping => 'Mua sắm';

  @override
  String get catFun => 'Giải trí';

  @override
  String get catGift => 'Hiếu hỷ';

  @override
  String get catOther => 'Khác';

  @override
  String get catSalary => 'Lương';

  @override
  String get catBonus => 'Thưởng';

  @override
  String get catOtherIn => 'Thu khác';

  @override
  String get tabStats => 'Thống kê';

  @override
  String get statsByCategory => 'Chi theo danh mục';

  @override
  String get statsYear => 'Cả năm';

  @override
  String get statsNoData => 'Chưa có số liệu';

  @override
  String get statsSaved => 'Tích luỹ năm';

  @override
  String get recurring => 'Khoản định kỳ';

  @override
  String get recurringEmpty =>
      'Chưa có khoản định kỳ. Thêm lương, tiền nhà... để app tự ghi mỗi tháng.';

  @override
  String get recurringAdd => 'Thêm khoản định kỳ';

  @override
  String get recurringDay => 'Ngày trong tháng';

  @override
  String get recurringAmount => 'Số tiền';

  @override
  String get recurringNote => 'Ghi chú';

  @override
  String get recurringSave => 'Lưu';

  @override
  String recurringEveryMonth(int day) {
    return 'Hằng tháng, ngày $day';
  }

  @override
  String get recurringDelete => 'Xoá';

  @override
  String get recurringDeleteNote => 'Giao dịch đã ghi vẫn giữ nguyên.';
}
