import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In vi, this message translates to:
  /// **'Túi Ấm'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get tabHome;

  /// No description provided for @tabTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get tabTransactions;

  /// No description provided for @addTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản'**
  String get addTransaction;

  /// No description provided for @thisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get thisMonth;

  /// No description provided for @balanceLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get balanceLeft;

  /// No description provided for @income.
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get expense;

  /// No description provided for @recent.
  ///
  /// In vi, this message translates to:
  /// **'Gần đây'**
  String get recent;

  /// No description provided for @seeAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get seeAll;

  /// No description provided for @emptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản nào'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In vi, this message translates to:
  /// **'Chạm nút + để ghi khoản đầu tiên.'**
  String get emptyBody;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @saveNeedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Gõ số tiền để lưu'**
  String get saveNeedAmount;

  /// No description provided for @quickTextHint.
  ///
  /// In vi, this message translates to:
  /// **'cà phê 45k'**
  String get quickTextHint;

  /// No description provided for @quickTextLabel.
  ///
  /// In vi, this message translates to:
  /// **'Gõ một câu'**
  String get quickTextLabel;

  /// No description provided for @note.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get note;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get yesterday;

  /// No description provided for @pickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get pickDate;

  /// No description provided for @category.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get category;

  /// No description provided for @saved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get saved;

  /// No description provided for @undo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get undo;

  /// No description provided for @deleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá'**
  String get deleted;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get delete;

  /// No description provided for @backspace.
  ///
  /// In vi, this message translates to:
  /// **'Xoá số cuối'**
  String get backspace;

  /// No description provided for @previousMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get nextMonth;

  /// No description provided for @lockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã để mở Túi Ấm'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu chỉ nằm trên máy này.'**
  String get lockSubtitle;

  /// No description provided for @lockUseBiometric.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vân tay hoặc khuôn mặt'**
  String get lockUseBiometric;

  /// No description provided for @lockBiometricReason.
  ///
  /// In vi, this message translates to:
  /// **'Mở Túi Ấm'**
  String get lockBiometricReason;

  /// No description provided for @lockWrong.
  ///
  /// In vi, this message translates to:
  /// **'Sai mã. Còn {left} lần thử.'**
  String lockWrong(int left);

  /// No description provided for @lockBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Thử sai nhiều lần. Chờ {seconds} giây rồi thử lại.'**
  String lockBlocked(int seconds);

  /// No description provided for @setupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mã 4 số'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã dùng khi không mở được bằng vân tay hoặc khuôn mặt. Nhớ kỹ mã này.'**
  String get setupSubtitle;

  /// No description provided for @setupConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mã'**
  String get setupConfirmTitle;

  /// No description provided for @setupMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Hai mã không khớp. Đặt lại nhé.'**
  String get setupMismatch;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo máy'**
  String get languageSystem;

  /// No description provided for @languageVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVi;

  /// No description provided for @languageEn.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @theme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo máy'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// No description provided for @textSize.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ'**
  String get textSize;

  /// No description provided for @textNormal.
  ///
  /// In vi, this message translates to:
  /// **'Vừa'**
  String get textNormal;

  /// No description provided for @textLarge.
  ///
  /// In vi, this message translates to:
  /// **'Lớn'**
  String get textLarge;

  /// No description provided for @textXLarge.
  ///
  /// In vi, this message translates to:
  /// **'Rất lớn'**
  String get textXLarge;

  /// No description provided for @privacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu được mã hoá và chỉ lưu trên máy này.'**
  String get privacyNote;

  /// No description provided for @dbErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được dữ liệu'**
  String get dbErrorTitle;

  /// No description provided for @dbErrorBody.
  ///
  /// In vi, this message translates to:
  /// **'Khoá mã hoá của dữ liệu trên máy này không còn. Hãy khôi phục từ file sao lưu.'**
  String get dbErrorBody;

  /// No description provided for @catFood.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get catFood;

  /// No description provided for @catMarket.
  ///
  /// In vi, this message translates to:
  /// **'Đi chợ'**
  String get catMarket;

  /// No description provided for @catTransport.
  ///
  /// In vi, this message translates to:
  /// **'Đi lại'**
  String get catTransport;

  /// No description provided for @catBills.
  ///
  /// In vi, this message translates to:
  /// **'Điện nước'**
  String get catBills;

  /// No description provided for @catHome.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cửa'**
  String get catHome;

  /// No description provided for @catKids.
  ///
  /// In vi, this message translates to:
  /// **'Con cái'**
  String get catKids;

  /// No description provided for @catHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khoẻ'**
  String get catHealth;

  /// No description provided for @catShopping.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get catShopping;

  /// No description provided for @catFun.
  ///
  /// In vi, this message translates to:
  /// **'Giải trí'**
  String get catFun;

  /// No description provided for @catGift.
  ///
  /// In vi, this message translates to:
  /// **'Hiếu hỷ'**
  String get catGift;

  /// No description provided for @catOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get catSalary;

  /// No description provided for @catBonus.
  ///
  /// In vi, this message translates to:
  /// **'Thưởng'**
  String get catBonus;

  /// No description provided for @catOtherIn.
  ///
  /// In vi, this message translates to:
  /// **'Thu khác'**
  String get catOtherIn;

  /// No description provided for @tabStats.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get tabStats;

  /// No description provided for @statsByCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chi theo danh mục'**
  String get statsByCategory;

  /// No description provided for @statsYear.
  ///
  /// In vi, this message translates to:
  /// **'Cả năm'**
  String get statsYear;

  /// No description provided for @statsNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số liệu'**
  String get statsNoData;

  /// No description provided for @statsSaved.
  ///
  /// In vi, this message translates to:
  /// **'Tích luỹ năm'**
  String get statsSaved;

  /// No description provided for @recurring.
  ///
  /// In vi, this message translates to:
  /// **'Khoản định kỳ'**
  String get recurring;

  /// No description provided for @recurringEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản định kỳ. Thêm lương, tiền nhà... để app tự ghi mỗi tháng.'**
  String get recurringEmpty;

  /// No description provided for @recurringAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản định kỳ'**
  String get recurringAdd;

  /// No description provided for @recurringDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trong tháng'**
  String get recurringDay;

  /// No description provided for @recurringAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get recurringAmount;

  /// No description provided for @recurringNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get recurringNote;

  /// No description provided for @recurringSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get recurringSave;

  /// No description provided for @recurringEveryMonth.
  ///
  /// In vi, this message translates to:
  /// **'Hằng tháng, ngày {day}'**
  String recurringEveryMonth(int day);

  /// No description provided for @recurringDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get recurringDelete;

  /// No description provided for @recurringDeleteNote.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã ghi vẫn giữ nguyên.'**
  String get recurringDeleteNote;

  /// No description provided for @tabBook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ'**
  String get tabBook;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm ghi chú, danh mục, số tiền'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get all;

  /// No description provided for @monthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthTitle(int month, int year);

  /// No description provided for @spendLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn được chi tháng này'**
  String get spendLeft;

  /// No description provided for @spentOfLimit.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi {spent} / {limit}'**
  String spentOfLimit(String spent, String limit);

  /// No description provided for @perDay.
  ///
  /// In vi, this message translates to:
  /// **'~{amount}/ngày'**
  String perDay(String amount);

  /// No description provided for @overBudget.
  ///
  /// In vi, this message translates to:
  /// **'Đã vượt hạn mức {amount}'**
  String overBudget(String amount);

  /// No description provided for @setBudgetCta.
  ///
  /// In vi, this message translates to:
  /// **'Đặt hạn mức chi tháng để biết mỗi ngày còn tiêu được bao nhiêu.'**
  String get setBudgetCta;

  /// No description provided for @setBudget.
  ///
  /// In vi, this message translates to:
  /// **'Đặt hạn mức'**
  String get setBudget;

  /// No description provided for @savedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Để dành'**
  String get savedLabel;

  /// No description provided for @mainGroups.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm chi chính'**
  String get mainGroups;

  /// No description provided for @editLimits.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hạn mức'**
  String get editLimits;

  /// No description provided for @upcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp đến hạn'**
  String get upcoming;

  /// No description provided for @recurringOn.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date} · định kỳ'**
  String recurringOn(String date);

  /// No description provided for @categoryLeft.
  ///
  /// In vi, this message translates to:
  /// **'{name} còn {amount} tháng này'**
  String categoryLeft(String name, String amount);

  /// No description provided for @categoryOver.
  ///
  /// In vi, this message translates to:
  /// **'{name} đã vượt hạn mức {amount}'**
  String categoryOver(String name, String amount);

  /// No description provided for @templates.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu nhanh'**
  String get templates;

  /// No description provided for @more.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get more;

  /// No description provided for @saveExpense.
  ///
  /// In vi, this message translates to:
  /// **'Lưu khoản chi'**
  String get saveExpense;

  /// No description provided for @saveIncome.
  ///
  /// In vi, this message translates to:
  /// **'Lưu khoản thu'**
  String get saveIncome;

  /// No description provided for @editTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Sửa khoản'**
  String get editTransaction;

  /// No description provided for @saveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get saveChanges;

  /// No description provided for @noteHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, vd. phở 40k'**
  String get noteHint;

  /// No description provided for @allCategories.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả danh mục'**
  String get allCategories;

  /// No description provided for @newCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục mới'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In vi, this message translates to:
  /// **'Sửa danh mục'**
  String get editCategory;

  /// No description provided for @categories.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categories;

  /// No description provided for @categoryNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục'**
  String get categoryNameLabel;

  /// No description provided for @iconLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng'**
  String get iconLabel;

  /// No description provided for @showInList.
  ///
  /// In vi, this message translates to:
  /// **'Hiện khi nhập'**
  String get showInList;

  /// No description provided for @hiddenTag.
  ///
  /// In vi, this message translates to:
  /// **'Đang ẩn'**
  String get hiddenTag;

  /// No description provided for @budgets.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức chi tháng'**
  String get budgets;

  /// No description provided for @budgetTotal.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức tổng'**
  String get budgetTotal;

  /// No description provided for @budgetTotalHint.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số tiền cả nhà định chi trong một tháng'**
  String get budgetTotalHint;

  /// No description provided for @useSuggestion.
  ///
  /// In vi, this message translates to:
  /// **'Điền theo trung bình 3 tháng trước'**
  String get useSuggestion;

  /// No description provided for @suggestionNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ số liệu 3 tháng trước để gợi ý.'**
  String get suggestionNone;

  /// No description provided for @noLimit.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt'**
  String get noLimit;

  /// No description provided for @amountHint.
  ///
  /// In vi, this message translates to:
  /// **'vd. 5tr, 500k, 1tr2'**
  String get amountHint;

  /// No description provided for @amountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get amountLabel;

  /// No description provided for @discardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khoản đang nhập?'**
  String get discardTitle;

  /// No description provided for @discardYes.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get discardYes;

  /// No description provided for @discardKeep.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tiếp'**
  String get discardKeep;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get cancel;

  /// No description provided for @removeLimit.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ hạn mức'**
  String get removeLimit;

  /// No description provided for @statsUp.
  ///
  /// In vi, this message translates to:
  /// **'Chi tăng {pct}% so với tháng trước'**
  String statsUp(int pct);

  /// No description provided for @statsDown.
  ///
  /// In vi, this message translates to:
  /// **'Chi giảm {pct}% so với tháng trước'**
  String statsDown(int pct);

  /// No description provided for @statsSame.
  ///
  /// In vi, this message translates to:
  /// **'Chi bằng tháng trước'**
  String get statsSame;

  /// No description provided for @statsSaveRate.
  ///
  /// In vi, this message translates to:
  /// **'Để dành {pct}% thu nhập'**
  String statsSaveRate(int pct);

  /// No description provided for @statsShiftUp.
  ///
  /// In vi, this message translates to:
  /// **'{name} tăng {pct}% so với trung bình 3 tháng trước'**
  String statsShiftUp(String name, int pct);

  /// No description provided for @statsShiftDown.
  ///
  /// In vi, this message translates to:
  /// **'{name} giảm {pct}% so với trung bình 3 tháng trước'**
  String statsShiftDown(String name, int pct);

  /// No description provided for @statsMonthExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chi trong tháng'**
  String get statsMonthExpense;

  /// No description provided for @statsTapBar.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào cột để xem số từng tháng'**
  String get statsTapBar;

  /// No description provided for @statsBarDetail.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}: thu {income}, chi {expense}'**
  String statsBarDetail(int month, String income, String expense);

  /// No description provided for @bookNetWorth.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản ròng'**
  String get bookNetWorth;

  /// No description provided for @bookGoldLand.
  ///
  /// In vi, this message translates to:
  /// **'Vàng, đất'**
  String get bookGoldLand;

  /// No description provided for @bookSavings.
  ///
  /// In vi, this message translates to:
  /// **'Sổ tiết kiệm'**
  String get bookSavings;

  /// No description provided for @bookLoans.
  ///
  /// In vi, this message translates to:
  /// **'Vay, cho vay'**
  String get bookLoans;

  /// No description provided for @bookGifts.
  ///
  /// In vi, this message translates to:
  /// **'Hiếu hỷ'**
  String get bookGifts;

  /// No description provided for @bookGoals.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu, quỹ khẩn cấp'**
  String get bookGoals;

  /// No description provided for @bookExport.
  ///
  /// In vi, this message translates to:
  /// **'Xuất báo cáo'**
  String get bookExport;

  /// No description provided for @exportSub.
  ///
  /// In vi, this message translates to:
  /// **'Excel, PDF'**
  String get exportSub;

  /// No description provided for @comingSoon.
  ///
  /// In vi, this message translates to:
  /// **'Sắp có'**
  String get comingSoon;

  /// No description provided for @itemCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} khoản'**
  String itemCount(int count);

  /// No description provided for @budgetCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} nhóm có hạn mức'**
  String budgetCount(int count);

  /// No description provided for @noResults.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy khoản nào'**
  String get noResults;

  /// No description provided for @filterCategory.
  ///
  /// In vi, this message translates to:
  /// **'Lọc danh mục'**
  String get filterCategory;

  /// No description provided for @clearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc'**
  String get clearFilter;

  /// No description provided for @pendingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xác nhận'**
  String get pendingTitle;

  /// No description provided for @pendingBanner.
  ///
  /// In vi, this message translates to:
  /// **'{count} khoản chờ xác nhận'**
  String pendingBanner(int count);

  /// No description provided for @view.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get view;

  /// No description provided for @pasteBank.
  ///
  /// In vi, this message translates to:
  /// **'Dán tin ngân hàng'**
  String get pasteBank;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In vi, this message translates to:
  /// **'Dán từ bộ nhớ tạm'**
  String get pasteFromClipboard;

  /// No description provided for @pasteHint.
  ///
  /// In vi, this message translates to:
  /// **'Dán một hoặc nhiều tin biến động số dư. Mỗi tin cách nhau một dòng trống.'**
  String get pasteHint;

  /// No description provided for @readMessages.
  ///
  /// In vi, this message translates to:
  /// **'Đọc tin'**
  String get readMessages;

  /// No description provided for @pasteSimilar.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} khoản giống khoản đã có (cùng số tiền, cách nhau dưới 3 giờ): xem lại trước khi Nhận'**
  String pasteSimilar(int count);

  /// No description provided for @pasteResult.
  ///
  /// In vi, this message translates to:
  /// **'Nhận {added} khoản · bỏ {skipped} tin trùng hoặc không phải giao dịch'**
  String pasteResult(int added, int skipped);

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Ghi'**
  String get confirm;

  /// No description provided for @dismiss.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get dismiss;

  /// No description provided for @confirmAll.
  ///
  /// In vi, this message translates to:
  /// **'Ghi tất cả'**
  String get confirmAll;

  /// No description provided for @pendingEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản nào chờ. Sao chép tin biến động số dư từ SMS hoặc app ngân hàng rồi dán vào đây.'**
  String get pendingEmpty;

  /// No description provided for @pendingPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Tin chỉ được đọc trên máy. App không lưu số tài khoản và nguyên văn tin.'**
  String get pendingPrivacy;

  /// No description provided for @clipboardEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bộ nhớ tạm đang trống'**
  String get clipboardEmpty;

  /// No description provided for @budgetNudge.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu · {name} đã dùng {pct}% hạn mức tháng'**
  String budgetNudge(String name, int pct);

  /// No description provided for @netWorthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản ròng (theo số bạn nhập)'**
  String get netWorthLabel;

  /// No description provided for @netWorthParts.
  ///
  /// In vi, this message translates to:
  /// **'Vàng, đất {a} · Tiết kiệm {d} · Cho vay {l} · Nợ {b}'**
  String netWorthParts(String a, String d, String l, String b);

  /// No description provided for @emergencyFund.
  ///
  /// In vi, this message translates to:
  /// **'Quỹ khẩn cấp'**
  String get emergencyFund;

  /// No description provided for @emergencyMonths.
  ///
  /// In vi, this message translates to:
  /// **'{months} / 6 tháng chi'**
  String emergencyMonths(String months);

  /// No description provided for @emergencyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nên có 3–6 tháng chi tiêu. Chi trung bình 3 tháng qua: {amount}/tháng.'**
  String emergencyHint(String amount);

  /// No description provided for @goalsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu, quỹ khẩn cấp'**
  String get goalsTitle;

  /// No description provided for @addGoal.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục tiêu'**
  String get addGoal;

  /// No description provided for @goalName.
  ///
  /// In vi, this message translates to:
  /// **'Tên mục tiêu'**
  String get goalName;

  /// No description provided for @goalTarget.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền cần'**
  String get goalTarget;

  /// No description provided for @goalSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã có'**
  String get goalSaved;

  /// No description provided for @addMoney.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiền'**
  String get addMoney;

  /// No description provided for @withdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút bớt'**
  String get withdraw;

  /// No description provided for @goalProgress.
  ///
  /// In vi, this message translates to:
  /// **'{saved} / {target}'**
  String goalProgress(String saved, String target);

  /// No description provided for @setAsEmergency.
  ///
  /// In vi, this message translates to:
  /// **'Đây là quỹ khẩn cấp'**
  String get setAsEmergency;

  /// No description provided for @goalsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mục tiêu như xe máy, học phí, du lịch, hoặc quỹ khẩn cấp 3–6 tháng chi.'**
  String get goalsEmpty;

  /// No description provided for @assetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vàng, đất'**
  String get assetsTitle;

  /// No description provided for @addAsset.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản'**
  String get addAsset;

  /// No description provided for @assetGoldType.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get assetGoldType;

  /// No description provided for @assetLandType.
  ///
  /// In vi, this message translates to:
  /// **'Đất, nhà'**
  String get assetLandType;

  /// No description provided for @assetOtherType.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get assetOtherType;

  /// No description provided for @assetName.
  ///
  /// In vi, this message translates to:
  /// **'Tên (vd. Nhẫn tròn 9999)'**
  String get assetName;

  /// No description provided for @quantity.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get quantity;

  /// No description provided for @unitChi.
  ///
  /// In vi, this message translates to:
  /// **'chỉ'**
  String get unitChi;

  /// No description provided for @unitLuong.
  ///
  /// In vi, this message translates to:
  /// **'lượng'**
  String get unitLuong;

  /// No description provided for @unitPricePer.
  ///
  /// In vi, this message translates to:
  /// **'Giá 1 {unit} hiện nay'**
  String unitPricePer(String unit);

  /// No description provided for @currentValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị hiện nay'**
  String get currentValue;

  /// No description provided for @costLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền đã mua (để tính lãi lỗ)'**
  String get costLabel;

  /// No description provided for @updateGoldPrice.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật giá vàng'**
  String get updateGoldPrice;

  /// No description provided for @profit.
  ///
  /// In vi, this message translates to:
  /// **'Lãi {amount}'**
  String profit(String amount);

  /// No description provided for @loss.
  ///
  /// In vi, this message translates to:
  /// **'Lỗ {amount}'**
  String loss(String amount);

  /// No description provided for @priceAsOf.
  ///
  /// In vi, this message translates to:
  /// **'Giá bạn nhập ngày {date}'**
  String priceAsOf(String date);

  /// No description provided for @assetsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ghi vàng, đất, nhà để thấy tài sản ròng của cả nhà.'**
  String get assetsEmpty;

  /// No description provided for @sold.
  ///
  /// In vi, this message translates to:
  /// **'Đã bán, bỏ khỏi sổ'**
  String get sold;

  /// No description provided for @depositsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ tiết kiệm'**
  String get depositsTitle;

  /// No description provided for @addDeposit.
  ///
  /// In vi, this message translates to:
  /// **'Thêm sổ'**
  String get addDeposit;

  /// No description provided for @bankLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get bankLabel;

  /// No description provided for @principalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền gửi'**
  String get principalLabel;

  /// No description provided for @rateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lãi suất (%/năm)'**
  String get rateLabel;

  /// No description provided for @termLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ hạn (tháng)'**
  String get termLabel;

  /// No description provided for @startLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày gửi'**
  String get startLabel;

  /// No description provided for @maturityOn.
  ///
  /// In vi, this message translates to:
  /// **'Đáo hạn {date}'**
  String maturityOn(String date);

  /// No description provided for @interestAtMaturity.
  ///
  /// In vi, this message translates to:
  /// **'Lãi dự kiến {amount}'**
  String interestAtMaturity(String amount);

  /// No description provided for @closeDeposit.
  ///
  /// In vi, this message translates to:
  /// **'Tất toán'**
  String get closeDeposit;

  /// No description provided for @closedTag.
  ///
  /// In vi, this message translates to:
  /// **'Đã tất toán'**
  String get closedTag;

  /// No description provided for @daysLeftCount.
  ///
  /// In vi, this message translates to:
  /// **'còn {days} ngày'**
  String daysLeftCount(int days);

  /// No description provided for @depositsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ghi sổ tiết kiệm để app nhắc ngày đáo hạn và tính lãi dự kiến.'**
  String get depositsEmpty;

  /// No description provided for @loansTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vay, cho vay'**
  String get loansTitle;

  /// No description provided for @addLoan.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản vay'**
  String get addLoan;

  /// No description provided for @lentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mình cho vay'**
  String get lentLabel;

  /// No description provided for @borrowedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mình đi vay'**
  String get borrowedLabel;

  /// No description provided for @personLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người'**
  String get personLabel;

  /// No description provided for @dueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả'**
  String get dueLabel;

  /// No description provided for @noDue.
  ///
  /// In vi, this message translates to:
  /// **'Không hạn'**
  String get noDue;

  /// No description provided for @toCollect.
  ///
  /// In vi, this message translates to:
  /// **'Phải thu {amount}'**
  String toCollect(String amount);

  /// No description provided for @toPay.
  ///
  /// In vi, this message translates to:
  /// **'Phải trả {amount}'**
  String toPay(String amount);

  /// No description provided for @addPayment.
  ///
  /// In vi, this message translates to:
  /// **'Ghi trả'**
  String get addPayment;

  /// No description provided for @paidTag.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get paidTag;

  /// No description provided for @remainingOf.
  ///
  /// In vi, this message translates to:
  /// **'Còn {remaining} / {total}'**
  String remainingOf(String remaining, String total);

  /// No description provided for @dueOn.
  ///
  /// In vi, this message translates to:
  /// **'Hạn {date}'**
  String dueOn(String date);

  /// No description provided for @overdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get overdue;

  /// No description provided for @loansEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ghi khoản cho người thân vay hoặc mình vay để không quên.'**
  String get loansEmpty;

  /// No description provided for @loansNote.
  ///
  /// In vi, this message translates to:
  /// **'Khoản vay không tính vào thu chi tháng.'**
  String get loansNote;

  /// No description provided for @giftsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiếu hỷ'**
  String get giftsTitle;

  /// No description provided for @addGift.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản hiếu hỷ'**
  String get addGift;

  /// No description provided for @giftGiven.
  ///
  /// In vi, this message translates to:
  /// **'Mình đi'**
  String get giftGiven;

  /// No description provided for @giftReceived.
  ///
  /// In vi, this message translates to:
  /// **'Mình nhận'**
  String get giftReceived;

  /// No description provided for @eventWedding.
  ///
  /// In vi, this message translates to:
  /// **'Đám cưới'**
  String get eventWedding;

  /// No description provided for @eventFuneral.
  ///
  /// In vi, this message translates to:
  /// **'Đám hiếu'**
  String get eventFuneral;

  /// No description provided for @eventNewborn.
  ///
  /// In vi, this message translates to:
  /// **'Đầy tháng'**
  String get eventNewborn;

  /// No description provided for @eventHousewarming.
  ///
  /// In vi, this message translates to:
  /// **'Tân gia'**
  String get eventHousewarming;

  /// No description provided for @eventBirthday.
  ///
  /// In vi, this message translates to:
  /// **'Sinh nhật'**
  String get eventBirthday;

  /// No description provided for @eventOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get eventOther;

  /// No description provided for @lastTimeFrom.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước {person} mừng mình {amount} ({date})'**
  String lastTimeFrom(String person, String amount, String date);

  /// No description provided for @alsoRecord.
  ///
  /// In vi, this message translates to:
  /// **'Ghi luôn vào thu chi'**
  String get alsoRecord;

  /// No description provided for @giftsSummary.
  ///
  /// In vi, this message translates to:
  /// **'Nhận {received} lần · đi {given} lần'**
  String giftsSummary(int received, int given);

  /// No description provided for @giftsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ghi mừng cưới, đám hiếu đi và nhận, để lần sau biết nên mừng lại bao nhiêu.'**
  String get giftsEmpty;

  /// No description provided for @searchByName.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên'**
  String get searchByName;

  /// No description provided for @dateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get dateLabel;

  /// No description provided for @depositLine.
  ///
  /// In vi, this message translates to:
  /// **'{rate}%/năm · {term} tháng · gửi {date}'**
  String depositLine(String rate, String term, String date);

  /// No description provided for @budgetsShort.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức'**
  String get budgetsShort;

  /// No description provided for @backupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu, khôi phục'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In vi, this message translates to:
  /// **'Tệp sao lưu được mã hoá bằng mật khẩu bạn đặt. Bạn tự chọn nơi cất (Zalo Cloud của mình, Drive, email cho chính mình…). Quên mật khẩu thì không mở được tệp.'**
  String get backupIntro;

  /// No description provided for @backupPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu tệp (ít nhất 6 ký tự)'**
  String get backupPassword;

  /// No description provided for @backupPassword2.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu'**
  String get backupPassword2;

  /// No description provided for @createBackup.
  ///
  /// In vi, this message translates to:
  /// **'Tạo và chia sẻ tệp sao lưu'**
  String get createBackup;

  /// No description provided for @lastBackup.
  ///
  /// In vi, this message translates to:
  /// **'Lần sao lưu gần nhất: {date}'**
  String lastBackup(String date);

  /// No description provided for @neverBackup.
  ///
  /// In vi, this message translates to:
  /// **'Chưa sao lưu lần nào'**
  String get neverBackup;

  /// No description provided for @restoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ tệp'**
  String get restoreTitle;

  /// No description provided for @restorePick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tệp sao lưu'**
  String get restorePick;

  /// No description provided for @restorePasswordAsk.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu của tệp'**
  String get restorePasswordAsk;

  /// No description provided for @restoreConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Tệp có {count} khoản, mới nhất ngày {date}. Toàn bộ dữ liệu trên máy này sẽ được thay bằng dữ liệu trong tệp.'**
  String restoreConfirm(int count, String date);

  /// No description provided for @restoreDo.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get restoreDo;

  /// No description provided for @restoreDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục dữ liệu'**
  String get restoreDone;

  /// No description provided for @errWrongPassword.
  ///
  /// In vi, this message translates to:
  /// **'Sai mật khẩu hoặc tệp hỏng'**
  String get errWrongPassword;

  /// No description provided for @errNotBackup.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải tệp sao lưu Túi Ấm'**
  String get errNotBackup;

  /// No description provided for @errNewer.
  ///
  /// In vi, this message translates to:
  /// **'Tệp tạo từ bản Túi Ấm mới hơn. Cập nhật app rồi thử lại.'**
  String get errNewer;

  /// No description provided for @passwordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Hai mật khẩu không khớp'**
  String get passwordMismatch;

  /// No description provided for @backupReminder.
  ///
  /// In vi, this message translates to:
  /// **'Đã lâu chưa sao lưu. Tạo tệp sao lưu để không mất dữ liệu khi đổi hay mất máy.'**
  String get backupReminder;

  /// No description provided for @backupNow.
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu ngay'**
  String get backupNow;

  /// No description provided for @shareFamily.
  ///
  /// In vi, this message translates to:
  /// **'Dùng chung với người nhà: gửi tệp và báo mật khẩu riêng (gọi điện, nói trực tiếp); người nhận mở Khôi phục từ tệp.'**
  String get shareFamily;

  /// No description provided for @dataTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu của bạn'**
  String get dataTitle;

  /// No description provided for @dataOnDevice.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ trên máy'**
  String get dataOnDevice;

  /// No description provided for @dataPoints.
  ///
  /// In vi, this message translates to:
  /// **'• Dữ liệu lưu trên máy này, mã hoá bằng khoá riêng của máy.\n• App không có tài khoản, không có máy chủ của chúng tôi, không gửi dữ liệu của bạn đi.\n• Mạng chỉ dùng khi bạn bật \"Tự cập nhật giá vàng\" (mặc định tắt): app chỉ tải bảng giá vàng chung, không gửi gì của bạn. Nút mở batdongsan.com chỉ mở trình duyệt.\n• Bật chế độ máy bay rồi dùng thử: mọi chức năng vẫn chạy, trừ cập nhật giá vàng, mua Premium hoặc ủng hộ.\n• Tệp chỉ rời máy khi bạn bấm chia sẻ: tệp sao lưu được mã hoá bằng mật khẩu; báo cáo Excel/PDF là bản đọc được, hãy gửi đúng người.'**
  String get dataPoints;

  /// No description provided for @dataCounts.
  ///
  /// In vi, this message translates to:
  /// **'{tx} khoản thu chi · {cats} danh mục'**
  String dataCounts(int tx, int cats);

  /// No description provided for @aboutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In vi, this message translates to:
  /// **'Túi Ấm giúp gia đình ghi thu chi nhanh, biết tháng này còn được tiêu bao nhiêu và thấy tài sản tích luỹ theo thời gian.'**
  String get aboutBody;

  /// No description provided for @version.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {v}'**
  String version(String v);

  /// No description provided for @landCompare.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu giá rao trên batdongsan.com'**
  String get landCompare;

  /// No description provided for @landCompareSub.
  ///
  /// In vi, this message translates to:
  /// **'Mở trình duyệt; giá rao chỉ để tham khảo, không phải giá giao dịch.'**
  String get landCompareSub;

  /// No description provided for @licenses.
  ///
  /// In vi, this message translates to:
  /// **'Giấy phép mã nguồn mở'**
  String get licenses;

  /// No description provided for @goldNow.
  ///
  /// In vi, this message translates to:
  /// **'Vàng SJC nay: {amount}/lượng (giá tiệm mua vào)'**
  String goldNow(String amount);

  /// No description provided for @goldAsOf.
  ///
  /// In vi, this message translates to:
  /// **'Giá ngày {date} · nguồn {source}'**
  String goldAsOf(String date, String source);

  /// No description provided for @goldGain.
  ///
  /// In vi, this message translates to:
  /// **'Vàng đang giữ: {text}'**
  String goldGain(String text);

  /// No description provided for @priceDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Giá vàng tự cập nhật khi bạn bật trong Cài đặt, còn lại do bạn nhập. Chỉ để tham khảo.'**
  String get priceDisclaimer;

  /// No description provided for @goldAuto.
  ///
  /// In vi, this message translates to:
  /// **'Tự cập nhật giá vàng'**
  String get goldAuto;

  /// No description provided for @goldAutoSub.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày tải giá vàng SJC (không gửi dữ liệu của bạn). Tắt thì app không dùng mạng.'**
  String get goldAutoSub;

  /// No description provided for @exportHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn kỳ rồi chọn định dạng. Tệp tạo ngay trên máy, bạn tự chọn nơi lưu hoặc gửi.'**
  String get exportHint;

  /// No description provided for @periodThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get periodLastMonth;

  /// No description provided for @periodThisYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm nay'**
  String get periodThisYear;

  /// No description provided for @periodLastYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm trước'**
  String get periodLastYear;

  /// No description provided for @exportPreview.
  ///
  /// In vi, this message translates to:
  /// **'{count} khoản · Thu {income} · Chi {expense}'**
  String exportPreview(int count, String income, String expense);

  /// No description provided for @exportExcel.
  ///
  /// In vi, this message translates to:
  /// **'Xuất Excel'**
  String get exportExcel;

  /// No description provided for @exportPdf.
  ///
  /// In vi, this message translates to:
  /// **'Xuất PDF'**
  String get exportPdf;

  /// No description provided for @exportEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ này chưa có khoản nào'**
  String get exportEmpty;

  /// No description provided for @premiumTitle.
  ///
  /// In vi, this message translates to:
  /// **'Premium & ủng hộ'**
  String get premiumTitle;

  /// No description provided for @premiumName.
  ///
  /// In vi, this message translates to:
  /// **'Túi Ấm Premium'**
  String get premiumName;

  /// No description provided for @premiumPoints.
  ///
  /// In vi, this message translates to:
  /// **'• Xuất báo cáo Excel và PDF theo tháng, theo năm\n• Mua một lần, dùng mãi, không thuê bao\n• Ghi chép, thống kê, sao lưu vẫn miễn phí'**
  String get premiumPoints;

  /// No description provided for @premiumBuy.
  ///
  /// In vi, this message translates to:
  /// **'Mua {price}'**
  String premiumBuy(String price);

  /// No description provided for @premiumOwned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có Premium. Cảm ơn bạn!'**
  String get premiumOwned;

  /// No description provided for @premiumLocked.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng Premium'**
  String get premiumLocked;

  /// No description provided for @restorePurchases.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục giao dịch mua'**
  String get restorePurchases;

  /// No description provided for @storeUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được cửa hàng ứng dụng. Kiểm tra mạng rồi thử lại.'**
  String get storeUnavailable;

  /// No description provided for @donateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ủng hộ tác giả'**
  String get donateTitle;

  /// No description provided for @donateBody.
  ///
  /// In vi, this message translates to:
  /// **'Túi Ấm miễn phí, không quảng cáo. Thấy hữu ích, bạn có thể mời tác giả ly cà phê. Ủng hộ không mở thêm tính năng.'**
  String get donateBody;

  /// No description provided for @thanksDonate.
  ///
  /// In vi, this message translates to:
  /// **'Cảm ơn bạn đã ủng hộ!'**
  String get thanksDonate;

  /// No description provided for @premiumUnlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở Premium. Cảm ơn bạn!'**
  String get premiumUnlocked;

  /// No description provided for @purchaseFailed.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch chưa thành công'**
  String get purchaseFailed;

  /// No description provided for @purchasePending.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đang chờ xử lý'**
  String get purchasePending;

  /// No description provided for @devUnlock.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử Premium (chỉ bản dev)'**
  String get devUnlock;

  /// No description provided for @reportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo thu chi'**
  String get reportTitle;

  /// No description provided for @reportSummary.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp'**
  String get reportSummary;

  /// No description provided for @reportTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get reportTransactions;

  /// No description provided for @reportByMonth.
  ///
  /// In vi, this message translates to:
  /// **'Theo tháng'**
  String get reportByMonth;

  /// No description provided for @reportByCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chi theo nhóm'**
  String get reportByCategory;

  /// No description provided for @colDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get colDate;

  /// No description provided for @colType.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get colType;

  /// No description provided for @colCategory.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm'**
  String get colCategory;

  /// No description provided for @colAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get colAmount;

  /// No description provided for @colNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get colNote;

  /// No description provided for @colShare.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ trọng'**
  String get colShare;

  /// No description provided for @colMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get colMonth;

  /// No description provided for @reportNet.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get reportNet;

  /// No description provided for @reportGenerated.
  ///
  /// In vi, this message translates to:
  /// **'Lập ngày'**
  String get reportGenerated;

  /// No description provided for @reportFooter.
  ///
  /// In vi, this message translates to:
  /// **'Túi Ấm · dữ liệu chỉ trên máy'**
  String get reportFooter;

  /// No description provided for @iosAutoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự ghi khi nhận tin (iPhone)'**
  String get iosAutoTitle;

  /// No description provided for @iosAutoIntro.
  ///
  /// In vi, this message translates to:
  /// **'Dùng Tự động hóa của app Phím tắt để mỗi tin ngân hàng đến là có một khoản chờ xác nhận. Tin vẫn xử lý trên máy, không gửi đi đâu.'**
  String get iosAutoIntro;

  /// No description provided for @iosAutoStep1.
  ///
  /// In vi, this message translates to:
  /// **'Mở app Phím tắt, chọn thẻ Tự động hóa, bấm dấu +.'**
  String get iosAutoStep1;

  /// No description provided for @iosAutoStep2.
  ///
  /// In vi, this message translates to:
  /// **'Chọn “Tin nhắn”, điền tên người gửi là ngân hàng của bạn (ví dụ Vietcombank).'**
  String get iosAutoStep2;

  /// No description provided for @iosAutoStep3.
  ///
  /// In vi, this message translates to:
  /// **'Chọn “Chạy ngay”, rồi thêm hành động ”Thêm tin ngân hàng” của Túi Ấm, đưa vào ”Nội dung tin nhắn”.'**
  String get iosAutoStep3;

  /// No description provided for @iosAutoStep4.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thử một tin: khoản mới hiện ở Chờ xác nhận. Túi Ấm không tự ghi sổ, bạn vẫn bấm Ghi hoặc Bỏ.'**
  String get iosAutoStep4;

  /// No description provided for @iosAutoNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đọc được tin nhắn SMS. Thông báo từ app ngân hàng thì iPhone không cho đọc; hãy dùng Dán tin hoặc Chia sẻ.'**
  String get iosAutoNote;

  /// No description provided for @iosAutoOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở app Phím tắt'**
  String get iosAutoOpen;

  /// No description provided for @notifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự ghi từ thông báo ngân hàng'**
  String get notifTitle;

  /// No description provided for @notifStep1.
  ///
  /// In vi, this message translates to:
  /// **'1. Giải thích: Túi Ấm đọc thông báo của app ngân hàng bạn chọn, xử lý ngay trên máy, chỉ tạo khoản chờ xác nhận, không tự ghi sổ và không gửi đi đâu.'**
  String get notifStep1;

  /// No description provided for @notifStep2.
  ///
  /// In vi, this message translates to:
  /// **'2. Đồng ý: thông báo ngân hàng có thể chứa thông tin nhạy cảm. Bạn đồng ý cho Túi Ấm đọc các app ở bước 3; tắt công tắc bất cứ lúc nào để rút lại.'**
  String get notifStep2;

  /// No description provided for @notifStep3.
  ///
  /// In vi, this message translates to:
  /// **'3. Chọn app ngân hàng cần đọc'**
  String get notifStep3;

  /// No description provided for @notifStep4.
  ///
  /// In vi, this message translates to:
  /// **'4. Cấp quyền: bấm nút bên dưới, tìm Túi Ấm trong danh sách và bật.'**
  String get notifStep4;

  /// No description provided for @notifStep5.
  ///
  /// In vi, this message translates to:
  /// **'5. Kiểm tra: nhờ ngân hàng gửi một biến động nhỏ, khoản mới sẽ hiện ở Chờ xác nhận.'**
  String get notifStep5;

  /// No description provided for @notifConsent.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý cho Túi Ấm đọc thông báo của các app đã chọn'**
  String get notifConsent;

  /// No description provided for @notifGrant.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt quyền thông báo'**
  String get notifGrant;

  /// No description provided for @notifPkgHint.
  ///
  /// In vi, this message translates to:
  /// **'Mã app, cách nhau dấu phẩy (ví dụ com.vcb.app)'**
  String get notifPkgHint;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'vi':
      return AppL10nVi();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
