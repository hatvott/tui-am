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
  /// **'Dùng Face ID hoặc vân tay'**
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
  /// **'Mã dùng khi không mở được bằng Face ID hoặc vân tay. Nhớ kỹ mã này.'**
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
