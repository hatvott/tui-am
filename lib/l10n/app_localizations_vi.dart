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
  String get lockUseBiometric => 'Dùng vân tay hoặc khuôn mặt';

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
      'Mã dùng khi không mở được bằng vân tay hoặc khuôn mặt. Nhớ kỹ mã này.';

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

  @override
  String get tabBook => 'Sổ';

  @override
  String get search => 'Tìm';

  @override
  String get searchHint => 'Tìm ghi chú, danh mục, số tiền';

  @override
  String get all => 'Tất cả';

  @override
  String monthTitle(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String get spendLeft => 'Còn được chi tháng này';

  @override
  String spentOfLimit(String spent, String limit) {
    return 'Đã chi $spent / $limit';
  }

  @override
  String perDay(String amount) {
    return '~$amount/ngày';
  }

  @override
  String overBudget(String amount) {
    return 'Đã vượt hạn mức $amount';
  }

  @override
  String get setBudgetCta =>
      'Đặt hạn mức chi tháng để biết mỗi ngày còn tiêu được bao nhiêu.';

  @override
  String get setBudget => 'Đặt hạn mức';

  @override
  String get savedLabel => 'Để dành';

  @override
  String get mainGroups => 'Nhóm chi chính';

  @override
  String get editLimits => 'Sửa hạn mức';

  @override
  String get upcoming => 'Sắp đến hạn';

  @override
  String recurringOn(String date) {
    return 'Ngày $date · định kỳ';
  }

  @override
  String categoryLeft(String name, String amount) {
    return '$name còn $amount tháng này';
  }

  @override
  String categoryOver(String name, String amount) {
    return '$name đã vượt hạn mức $amount';
  }

  @override
  String get templates => 'Mẫu nhanh';

  @override
  String get more => 'Thêm';

  @override
  String get saveExpense => 'Lưu khoản chi';

  @override
  String get saveIncome => 'Lưu khoản thu';

  @override
  String get editTransaction => 'Sửa khoản';

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get noteHint => 'Ghi chú, vd. phở 40k';

  @override
  String get allCategories => 'Tất cả danh mục';

  @override
  String get newCategory => 'Danh mục mới';

  @override
  String get editCategory => 'Sửa danh mục';

  @override
  String get categories => 'Danh mục';

  @override
  String get categoryNameLabel => 'Tên danh mục';

  @override
  String get iconLabel => 'Biểu tượng';

  @override
  String get showInList => 'Hiện khi nhập';

  @override
  String get hiddenTag => 'Đang ẩn';

  @override
  String get budgets => 'Hạn mức chi tháng';

  @override
  String get budgetTotal => 'Hạn mức tổng';

  @override
  String get budgetTotalHint => 'Tổng số tiền cả nhà định chi trong một tháng';

  @override
  String get useSuggestion => 'Điền theo trung bình 3 tháng trước';

  @override
  String get suggestionNone => 'Chưa đủ số liệu 3 tháng trước để gợi ý.';

  @override
  String get noLimit => 'Chưa đặt';

  @override
  String get amountHint => 'vd. 5tr, 500k, 1tr2';

  @override
  String get amountLabel => 'Số tiền';

  @override
  String get discardTitle => 'Bỏ khoản đang nhập?';

  @override
  String get discardYes => 'Bỏ';

  @override
  String get discardKeep => 'Nhập tiếp';

  @override
  String get cancel => 'Huỷ';

  @override
  String get removeLimit => 'Bỏ hạn mức';

  @override
  String statsUp(int pct) {
    return 'Chi tăng $pct% so với tháng trước';
  }

  @override
  String statsDown(int pct) {
    return 'Chi giảm $pct% so với tháng trước';
  }

  @override
  String get statsSame => 'Chi bằng tháng trước';

  @override
  String statsSaveRate(int pct) {
    return 'Để dành $pct% thu nhập';
  }

  @override
  String statsShiftUp(String name, int pct) {
    return '$name tăng $pct% so với trung bình 3 tháng trước';
  }

  @override
  String statsShiftDown(String name, int pct) {
    return '$name giảm $pct% so với trung bình 3 tháng trước';
  }

  @override
  String get statsMonthExpense => 'Chi trong tháng';

  @override
  String get statsTapBar => 'Chạm vào cột để xem số từng tháng';

  @override
  String statsBarDetail(int month, String income, String expense) {
    return 'Tháng $month: thu $income, chi $expense';
  }

  @override
  String get bookNetWorth => 'Tài sản ròng';

  @override
  String get bookGoldLand => 'Vàng, đất';

  @override
  String get bookSavings => 'Sổ tiết kiệm';

  @override
  String get bookLoans => 'Vay, cho vay';

  @override
  String get bookGifts => 'Hiếu hỷ';

  @override
  String get bookGoals => 'Mục tiêu, quỹ khẩn cấp';

  @override
  String get bookExport => 'Xuất báo cáo';

  @override
  String get exportSub => 'Excel, PDF';

  @override
  String get comingSoon => 'Sắp có';

  @override
  String itemCount(int count) {
    return '$count khoản';
  }

  @override
  String budgetCount(int count) {
    return '$count nhóm có hạn mức';
  }

  @override
  String get noResults => 'Không tìm thấy khoản nào';

  @override
  String get filterCategory => 'Lọc danh mục';

  @override
  String get clearFilter => 'Bỏ lọc';

  @override
  String get pendingTitle => 'Chờ xác nhận';

  @override
  String pendingBanner(int count) {
    return '$count khoản chờ xác nhận';
  }

  @override
  String get view => 'Xem';

  @override
  String get pasteBank => 'Dán tin ngân hàng';

  @override
  String get pasteFromClipboard => 'Dán từ bộ nhớ tạm';

  @override
  String get pasteHint =>
      'Dán một hoặc nhiều tin biến động số dư. Mỗi tin cách nhau một dòng trống.';

  @override
  String get readMessages => 'Đọc tin';

  @override
  String pasteSimilar(int count) {
    return 'Có $count khoản giống khoản đã có (cùng số tiền, cách nhau dưới 3 giờ): xem lại trước khi Nhận';
  }

  @override
  String pasteResult(int added, int skipped) {
    return 'Nhận $added khoản · bỏ $skipped tin trùng hoặc không phải giao dịch';
  }

  @override
  String get confirm => 'Ghi';

  @override
  String get dismiss => 'Bỏ';

  @override
  String get confirmAll => 'Ghi tất cả';

  @override
  String get pendingEmpty =>
      'Chưa có khoản nào chờ. Sao chép tin biến động số dư từ SMS hoặc app ngân hàng rồi dán vào đây.';

  @override
  String get pendingPrivacy =>
      'Tin chỉ được đọc trên máy. App không lưu số tài khoản và nguyên văn tin.';

  @override
  String get clipboardEmpty => 'Bộ nhớ tạm đang trống';

  @override
  String budgetNudge(String name, int pct) {
    return 'Đã lưu · $name đã dùng $pct% hạn mức tháng';
  }

  @override
  String get netWorthLabel => 'Tài sản ròng (theo số bạn nhập)';

  @override
  String netWorthParts(String a, String d, String l, String b) {
    return 'Vàng, đất $a · Tiết kiệm $d · Cho vay $l · Nợ $b';
  }

  @override
  String get emergencyFund => 'Quỹ khẩn cấp';

  @override
  String emergencyMonths(String months) {
    return '$months / 6 tháng chi';
  }

  @override
  String emergencyHint(String amount) {
    return 'Nên có 3–6 tháng chi tiêu. Chi trung bình 3 tháng qua: $amount/tháng.';
  }

  @override
  String get goalsTitle => 'Mục tiêu, quỹ khẩn cấp';

  @override
  String get addGoal => 'Thêm mục tiêu';

  @override
  String get goalName => 'Tên mục tiêu';

  @override
  String get goalTarget => 'Số tiền cần';

  @override
  String get goalSaved => 'Đã có';

  @override
  String get addMoney => 'Thêm tiền';

  @override
  String get withdraw => 'Rút bớt';

  @override
  String goalProgress(String saved, String target) {
    return '$saved / $target';
  }

  @override
  String get setAsEmergency => 'Đây là quỹ khẩn cấp';

  @override
  String get goalsEmpty =>
      'Đặt mục tiêu như xe máy, học phí, du lịch, hoặc quỹ khẩn cấp 3–6 tháng chi.';

  @override
  String get assetsTitle => 'Vàng, đất';

  @override
  String get addAsset => 'Thêm tài sản';

  @override
  String get assetGoldType => 'Vàng';

  @override
  String get assetLandType => 'Đất, nhà';

  @override
  String get assetOtherType => 'Khác';

  @override
  String get assetName => 'Tên (vd. Nhẫn tròn 9999)';

  @override
  String get quantity => 'Số lượng';

  @override
  String get unitChi => 'chỉ';

  @override
  String get unitLuong => 'lượng';

  @override
  String unitPricePer(String unit) {
    return 'Giá 1 $unit hiện nay';
  }

  @override
  String get currentValue => 'Giá trị hiện nay';

  @override
  String get costLabel => 'Tổng tiền đã mua (để tính lãi lỗ)';

  @override
  String get updateGoldPrice => 'Cập nhật giá vàng';

  @override
  String profit(String amount) {
    return 'Lãi $amount';
  }

  @override
  String loss(String amount) {
    return 'Lỗ $amount';
  }

  @override
  String priceAsOf(String date) {
    return 'Giá bạn nhập ngày $date';
  }

  @override
  String get assetsEmpty =>
      'Ghi vàng, đất, nhà để thấy tài sản ròng của cả nhà.';

  @override
  String get sold => 'Đã bán, bỏ khỏi sổ';

  @override
  String get depositsTitle => 'Sổ tiết kiệm';

  @override
  String get addDeposit => 'Thêm sổ';

  @override
  String get bankLabel => 'Ngân hàng';

  @override
  String get principalLabel => 'Số tiền gửi';

  @override
  String get rateLabel => 'Lãi suất (%/năm)';

  @override
  String get termLabel => 'Kỳ hạn (tháng)';

  @override
  String get startLabel => 'Ngày gửi';

  @override
  String maturityOn(String date) {
    return 'Đáo hạn $date';
  }

  @override
  String interestAtMaturity(String amount) {
    return 'Lãi dự kiến $amount';
  }

  @override
  String get closeDeposit => 'Tất toán';

  @override
  String get closedTag => 'Đã tất toán';

  @override
  String daysLeftCount(int days) {
    return 'còn $days ngày';
  }

  @override
  String get depositsEmpty =>
      'Ghi sổ tiết kiệm để app nhắc ngày đáo hạn và tính lãi dự kiến.';

  @override
  String get loansTitle => 'Vay, cho vay';

  @override
  String get addLoan => 'Thêm khoản vay';

  @override
  String get lentLabel => 'Mình cho vay';

  @override
  String get borrowedLabel => 'Mình đi vay';

  @override
  String get personLabel => 'Người';

  @override
  String get dueLabel => 'Hạn trả';

  @override
  String get noDue => 'Không hạn';

  @override
  String toCollect(String amount) {
    return 'Phải thu $amount';
  }

  @override
  String toPay(String amount) {
    return 'Phải trả $amount';
  }

  @override
  String get addPayment => 'Ghi trả';

  @override
  String get paidTag => 'Đã xong';

  @override
  String remainingOf(String remaining, String total) {
    return 'Còn $remaining / $total';
  }

  @override
  String dueOn(String date) {
    return 'Hạn $date';
  }

  @override
  String get overdue => 'Quá hạn';

  @override
  String get loansEmpty =>
      'Ghi khoản cho người thân vay hoặc mình vay để không quên.';

  @override
  String get loansNote => 'Khoản vay không tính vào thu chi tháng.';

  @override
  String get giftsTitle => 'Hiếu hỷ';

  @override
  String get addGift => 'Thêm khoản hiếu hỷ';

  @override
  String get giftGiven => 'Mình đi';

  @override
  String get giftReceived => 'Mình nhận';

  @override
  String get eventWedding => 'Đám cưới';

  @override
  String get eventFuneral => 'Đám hiếu';

  @override
  String get eventNewborn => 'Đầy tháng';

  @override
  String get eventHousewarming => 'Tân gia';

  @override
  String get eventBirthday => 'Sinh nhật';

  @override
  String get eventOther => 'Khác';

  @override
  String lastTimeFrom(String person, String amount, String date) {
    return 'Lần trước $person mừng mình $amount ($date)';
  }

  @override
  String get alsoRecord => 'Ghi luôn vào thu chi';

  @override
  String giftsSummary(int received, int given) {
    return 'Nhận $received lần · đi $given lần';
  }

  @override
  String get giftsEmpty =>
      'Ghi mừng cưới, đám hiếu đi và nhận, để lần sau biết nên mừng lại bao nhiêu.';

  @override
  String get searchByName => 'Tìm theo tên';

  @override
  String get dateLabel => 'Ngày';

  @override
  String depositLine(String rate, String term, String date) {
    return '$rate%/năm · $term tháng · gửi $date';
  }

  @override
  String get budgetsShort => 'Hạn mức';

  @override
  String get backupTitle => 'Sao lưu, khôi phục';

  @override
  String get backupIntro =>
      'Tệp sao lưu được mã hoá bằng mật khẩu bạn đặt. Bạn tự chọn nơi cất (Zalo Cloud của mình, Drive, email cho chính mình…). Quên mật khẩu thì không mở được tệp.';

  @override
  String get backupPassword => 'Mật khẩu tệp (ít nhất 6 ký tự)';

  @override
  String get backupPassword2 => 'Nhập lại mật khẩu';

  @override
  String get createBackup => 'Tạo và chia sẻ tệp sao lưu';

  @override
  String lastBackup(String date) {
    return 'Lần sao lưu gần nhất: $date';
  }

  @override
  String get neverBackup => 'Chưa sao lưu lần nào';

  @override
  String get restoreTitle => 'Khôi phục từ tệp';

  @override
  String get restorePick => 'Chọn tệp sao lưu';

  @override
  String get restorePasswordAsk => 'Mật khẩu của tệp';

  @override
  String restoreConfirm(int count, String date) {
    return 'Tệp có $count khoản, mới nhất ngày $date. Toàn bộ dữ liệu trên máy này sẽ được thay bằng dữ liệu trong tệp.';
  }

  @override
  String get restoreDo => 'Khôi phục';

  @override
  String get restoreDone => 'Đã khôi phục dữ liệu';

  @override
  String get errWrongPassword => 'Sai mật khẩu hoặc tệp hỏng';

  @override
  String get errNotBackup => 'Đây không phải tệp sao lưu Túi Ấm';

  @override
  String get errNewer =>
      'Tệp tạo từ bản Túi Ấm mới hơn. Cập nhật app rồi thử lại.';

  @override
  String get passwordMismatch => 'Hai mật khẩu không khớp';

  @override
  String get backupReminder =>
      'Đã lâu chưa sao lưu. Tạo tệp sao lưu để không mất dữ liệu khi đổi hay mất máy.';

  @override
  String get backupNow => 'Sao lưu ngay';

  @override
  String get shareFamily =>
      'Dùng chung với người nhà: gửi tệp và báo mật khẩu riêng (gọi điện, nói trực tiếp); người nhận mở Khôi phục từ tệp.';

  @override
  String get dataTitle => 'Dữ liệu của bạn';

  @override
  String get dataOnDevice => 'Chỉ trên máy';

  @override
  String get dataPoints =>
      '• Dữ liệu lưu trên máy này, mã hoá bằng khoá riêng của máy.\n• App không có tài khoản, không có máy chủ của chúng tôi, không gửi dữ liệu của bạn đi.\n• Mạng chỉ dùng khi bạn bật \"Tự cập nhật giá vàng\" (mặc định tắt): app chỉ tải bảng giá vàng chung, không gửi gì của bạn. Nút mở batdongsan.com chỉ mở trình duyệt.\n• Bật chế độ máy bay rồi dùng thử: mọi chức năng vẫn chạy, trừ cập nhật giá vàng, mua Premium hoặc ủng hộ.\n• Tệp chỉ rời máy khi bạn bấm chia sẻ: tệp sao lưu được mã hoá bằng mật khẩu; báo cáo Excel/PDF là bản đọc được, hãy gửi đúng người.';

  @override
  String dataCounts(int tx, int cats) {
    return '$tx khoản thu chi · $cats danh mục';
  }

  @override
  String get aboutTitle => 'Giới thiệu';

  @override
  String get aboutBody =>
      'Túi Ấm giúp gia đình ghi thu chi nhanh, biết tháng này còn được tiêu bao nhiêu và thấy tài sản tích luỹ theo thời gian.';

  @override
  String version(String v) {
    return 'Phiên bản $v';
  }

  @override
  String get landCompare => 'Đối chiếu giá rao trên batdongsan.com';

  @override
  String get landCompareSub =>
      'Mở trình duyệt; giá rao chỉ để tham khảo, không phải giá giao dịch.';

  @override
  String get licenses => 'Giấy phép mã nguồn mở';

  @override
  String goldNow(String amount) {
    return 'Vàng SJC nay: $amount/lượng (giá tiệm mua vào)';
  }

  @override
  String goldAsOf(String date, String source) {
    return 'Giá ngày $date · nguồn $source';
  }

  @override
  String goldGain(String text) {
    return 'Vàng đang giữ: $text';
  }

  @override
  String get priceDisclaimer =>
      'Giá vàng tự cập nhật khi bạn bật trong Cài đặt, còn lại do bạn nhập. Chỉ để tham khảo.';

  @override
  String get goldAuto => 'Tự cập nhật giá vàng';

  @override
  String get goldAutoSub =>
      'Mỗi ngày tải giá vàng SJC (không gửi dữ liệu của bạn). Tắt thì app không dùng mạng.';

  @override
  String get exportHint =>
      'Chọn kỳ rồi chọn định dạng. Tệp tạo ngay trên máy, bạn tự chọn nơi lưu hoặc gửi.';

  @override
  String get periodThisMonth => 'Tháng này';

  @override
  String get periodLastMonth => 'Tháng trước';

  @override
  String get periodThisYear => 'Năm nay';

  @override
  String get periodLastYear => 'Năm trước';

  @override
  String exportPreview(int count, String income, String expense) {
    return '$count khoản · Thu $income · Chi $expense';
  }

  @override
  String get exportExcel => 'Xuất Excel';

  @override
  String get exportPdf => 'Xuất PDF';

  @override
  String get exportEmpty => 'Kỳ này chưa có khoản nào';

  @override
  String get premiumTitle => 'Premium & ủng hộ';

  @override
  String get premiumName => 'Túi Ấm Premium';

  @override
  String get premiumPoints =>
      '• Xuất báo cáo Excel và PDF theo tháng, theo năm\n• Mua một lần, dùng mãi, không thuê bao\n• Ghi chép, thống kê, sao lưu vẫn miễn phí';

  @override
  String premiumBuy(String price) {
    return 'Mua $price';
  }

  @override
  String get premiumOwned => 'Bạn đã có Premium. Cảm ơn bạn!';

  @override
  String get premiumLocked => 'Tính năng Premium';

  @override
  String get restorePurchases => 'Khôi phục giao dịch mua';

  @override
  String get storeUnavailable =>
      'Chưa kết nối được cửa hàng ứng dụng. Kiểm tra mạng rồi thử lại.';

  @override
  String get donateTitle => 'Ủng hộ tác giả';

  @override
  String get donateBody =>
      'Túi Ấm miễn phí, không quảng cáo. Thấy hữu ích, bạn có thể mời tác giả ly cà phê. Ủng hộ không mở thêm tính năng.';

  @override
  String get thanksDonate => 'Cảm ơn bạn đã ủng hộ!';

  @override
  String get premiumUnlocked => 'Đã mở Premium. Cảm ơn bạn!';

  @override
  String get purchaseFailed => 'Giao dịch chưa thành công';

  @override
  String get purchasePending => 'Giao dịch đang chờ xử lý';

  @override
  String get devUnlock => 'Mở thử Premium (chỉ bản dev)';

  @override
  String get reportTitle => 'Báo cáo thu chi';

  @override
  String get reportSummary => 'Tổng hợp';

  @override
  String get reportTransactions => 'Giao dịch';

  @override
  String get reportByMonth => 'Theo tháng';

  @override
  String get reportByCategory => 'Chi theo nhóm';

  @override
  String get colDate => 'Ngày';

  @override
  String get colType => 'Loại';

  @override
  String get colCategory => 'Nhóm';

  @override
  String get colAmount => 'Số tiền';

  @override
  String get colNote => 'Ghi chú';

  @override
  String get colShare => 'Tỷ trọng';

  @override
  String get colMonth => 'Tháng';

  @override
  String get reportNet => 'Còn lại';

  @override
  String get reportGenerated => 'Lập ngày';

  @override
  String get reportFooter => 'Túi Ấm · dữ liệu chỉ trên máy';

  @override
  String get iosAutoTitle => 'Tự ghi khi nhận tin (iPhone)';

  @override
  String get iosAutoIntro =>
      'Dùng Tự động hóa của app Phím tắt để mỗi tin ngân hàng đến là có một khoản chờ xác nhận. Tin vẫn xử lý trên máy, không gửi đi đâu.';

  @override
  String get iosAutoStep1 =>
      'Mở app Phím tắt, chọn thẻ Tự động hóa, bấm dấu +.';

  @override
  String get iosAutoStep2 =>
      'Chọn “Tin nhắn”, điền tên người gửi là ngân hàng của bạn (ví dụ Vietcombank).';

  @override
  String get iosAutoStep3 =>
      'Chọn “Chạy ngay”, rồi thêm hành động ”Thêm tin ngân hàng” của Túi Ấm, đưa vào ”Nội dung tin nhắn”.';

  @override
  String get iosAutoStep4 =>
      'Gửi thử một tin: khoản mới hiện ở Chờ xác nhận. Túi Ấm không tự ghi sổ, bạn vẫn bấm Ghi hoặc Bỏ.';

  @override
  String get iosAutoNote =>
      'Chỉ đọc được tin nhắn SMS. Thông báo từ app ngân hàng thì iPhone không cho đọc; hãy dùng Dán tin hoặc Chia sẻ.';

  @override
  String get iosAutoOpen => 'Mở app Phím tắt';

  @override
  String get notifTitle => 'Tự ghi từ thông báo ngân hàng';

  @override
  String get notifStep1 =>
      '1. Giải thích: Túi Ấm đọc thông báo của app ngân hàng bạn chọn, xử lý ngay trên máy, chỉ tạo khoản chờ xác nhận, không tự ghi sổ và không gửi đi đâu.';

  @override
  String get notifStep2 =>
      '2. Đồng ý: thông báo ngân hàng có thể chứa thông tin nhạy cảm. Bạn đồng ý cho Túi Ấm đọc các app ở bước 3; tắt công tắc bất cứ lúc nào để rút lại.';

  @override
  String get notifStep3 => '3. Chọn app ngân hàng cần đọc';

  @override
  String get notifStep4 =>
      '4. Cấp quyền: bấm nút bên dưới, tìm Túi Ấm trong danh sách và bật.';

  @override
  String get notifStep5 =>
      '5. Kiểm tra: nhờ ngân hàng gửi một biến động nhỏ, khoản mới sẽ hiện ở Chờ xác nhận.';

  @override
  String get notifConsent =>
      'Tôi đồng ý cho Túi Ấm đọc thông báo của các app đã chọn';

  @override
  String get notifGrant => 'Mở cài đặt quyền thông báo';

  @override
  String get notifPkgHint => 'Mã app, cách nhau dấu phẩy (ví dụ com.vcb.app)';
}
