// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Túi Ấm';

  @override
  String get tabHome => 'Home';

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get addTransaction => 'Add entry';

  @override
  String get thisMonth => 'This month';

  @override
  String get balanceLeft => 'Left';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Spent';

  @override
  String get recent => 'Recent';

  @override
  String get seeAll => 'See all';

  @override
  String get emptyTitle => 'No entries yet';

  @override
  String get emptyBody => 'Tap + to add your first one.';

  @override
  String get save => 'Save';

  @override
  String get saveNeedAmount => 'Enter an amount to save';

  @override
  String get quickTextHint => 'coffee 45k';

  @override
  String get quickTextLabel => 'Type a sentence';

  @override
  String get note => 'Note';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get category => 'Category';

  @override
  String get saved => 'Saved';

  @override
  String get undo => 'Undo';

  @override
  String get deleted => 'Deleted';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get delete => 'Delete';

  @override
  String get backspace => 'Delete last digit';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get lockTitle => 'Enter your code to open Túi Ấm';

  @override
  String get lockSubtitle => 'Your data stays on this device.';

  @override
  String get lockUseBiometric => 'Use Face ID or fingerprint';

  @override
  String get lockBiometricReason => 'Open Túi Ấm';

  @override
  String lockWrong(int left) {
    return 'Wrong code. $left tries left.';
  }

  @override
  String lockBlocked(int seconds) {
    return 'Too many wrong tries. Wait $seconds seconds.';
  }

  @override
  String get setupTitle => 'Set a 4-digit code';

  @override
  String get setupSubtitle =>
      'Used when Face ID or fingerprint is unavailable. Remember it.';

  @override
  String get setupConfirmTitle => 'Enter the code again';

  @override
  String get setupMismatch => 'Codes do not match. Try again.';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get textSize => 'Text size';

  @override
  String get textNormal => 'Normal';

  @override
  String get textLarge => 'Large';

  @override
  String get textXLarge => 'Extra large';

  @override
  String get privacyNote =>
      'Your data is encrypted and stored only on this device.';

  @override
  String get dbErrorTitle => 'Cannot open your data';

  @override
  String get dbErrorBody =>
      'The encryption key for the data on this device is gone. Restore from a backup file.';

  @override
  String get catFood => 'Food';

  @override
  String get catMarket => 'Groceries';

  @override
  String get catTransport => 'Transport';

  @override
  String get catBills => 'Utilities';

  @override
  String get catHome => 'Home';

  @override
  String get catKids => 'Kids';

  @override
  String get catHealth => 'Health';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catFun => 'Fun';

  @override
  String get catGift => 'Gifts & events';

  @override
  String get catOther => 'Other';

  @override
  String get catSalary => 'Salary';

  @override
  String get catBonus => 'Bonus';

  @override
  String get catOtherIn => 'Other income';

  @override
  String get tabStats => 'Stats';

  @override
  String get statsByCategory => 'Spending by category';

  @override
  String get statsYear => 'Whole year';

  @override
  String get statsNoData => 'No data yet';

  @override
  String get statsSaved => 'Saved this year';

  @override
  String get recurring => 'Recurring';

  @override
  String get recurringEmpty =>
      'No recurring items yet. Add salary, rent... and the app records them every month.';

  @override
  String get recurringAdd => 'Add recurring';

  @override
  String get recurringDay => 'Day of month';

  @override
  String get recurringAmount => 'Amount';

  @override
  String get recurringNote => 'Note';

  @override
  String get recurringSave => 'Save';

  @override
  String recurringEveryMonth(int day) {
    return 'Monthly, day $day';
  }

  @override
  String get recurringDelete => 'Delete';

  @override
  String get recurringDeleteNote => 'Transactions already recorded are kept.';

  @override
  String get tabBook => 'Book';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search notes, categories, amounts';

  @override
  String get all => 'All';

  @override
  String monthTitle(int month, int year) {
    return '$month/$year';
  }

  @override
  String get spendLeft => 'Left to spend this month';

  @override
  String spentOfLimit(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String perDay(String amount) {
    return '~$amount/day';
  }

  @override
  String overBudget(String amount) {
    return 'Over the limit by $amount';
  }

  @override
  String get setBudgetCta =>
      'Set a monthly limit to see how much you can spend each day.';

  @override
  String get setBudget => 'Set a limit';

  @override
  String get savedLabel => 'Saved';

  @override
  String get mainGroups => 'Main spending';

  @override
  String get editLimits => 'Edit limits';

  @override
  String get upcoming => 'Coming up';

  @override
  String recurringOn(String date) {
    return '$date · recurring';
  }

  @override
  String categoryLeft(String name, String amount) {
    return '$name: $amount left this month';
  }

  @override
  String categoryOver(String name, String amount) {
    return '$name is over the limit by $amount';
  }

  @override
  String get templates => 'Quick picks';

  @override
  String get more => 'More';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get saveIncome => 'Save income';

  @override
  String get editTransaction => 'Edit entry';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get noteHint => 'Note, e.g. pho 40k';

  @override
  String get allCategories => 'All categories';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categories => 'Categories';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get iconLabel => 'Icon';

  @override
  String get showInList => 'Show when adding';

  @override
  String get hiddenTag => 'Hidden';

  @override
  String get budgets => 'Monthly limits';

  @override
  String get budgetTotal => 'Total limit';

  @override
  String get budgetTotalHint => 'What the family plans to spend in a month';

  @override
  String get useSuggestion => 'Fill from the last 3 months';

  @override
  String get suggestionNone => 'Not enough data from the last 3 months yet.';

  @override
  String get noLimit => 'Not set';

  @override
  String get amountHint => 'e.g. 5m, 500k';

  @override
  String get amountLabel => 'Amount';

  @override
  String get cancel => 'Cancel';

  @override
  String get removeLimit => 'Remove limit';

  @override
  String statsUp(int pct) {
    return 'Spending up $pct% vs last month';
  }

  @override
  String statsDown(int pct) {
    return 'Spending down $pct% vs last month';
  }

  @override
  String get statsSame => 'Spending same as last month';

  @override
  String statsSaveRate(int pct) {
    return 'Saved $pct% of income';
  }

  @override
  String get statsMonthExpense => 'Spent this month';

  @override
  String get statsTapBar => 'Tap a bar to see that month';

  @override
  String statsBarDetail(int month, String income, String expense) {
    return 'Month $month: in $income, out $expense';
  }

  @override
  String get bookNetWorth => 'Net worth';

  @override
  String get bookGoldLand => 'Gold, land';

  @override
  String get bookSavings => 'Savings deposits';

  @override
  String get bookLoans => 'Loans';

  @override
  String get bookGifts => 'Weddings & funerals';

  @override
  String get bookGoals => 'Goals, emergency fund';

  @override
  String get bookExport => 'Export';

  @override
  String get exportSub => 'Excel, PDF';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String itemCount(int count) {
    return '$count items';
  }

  @override
  String budgetCount(int count) {
    return '$count limits set';
  }

  @override
  String get noResults => 'No matching entries';

  @override
  String get filterCategory => 'Filter category';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get pendingTitle => 'To confirm';

  @override
  String pendingBanner(int count) {
    return '$count entries to confirm';
  }

  @override
  String get view => 'View';

  @override
  String get pasteBank => 'Paste bank message';

  @override
  String get pasteFromClipboard => 'Paste from clipboard';

  @override
  String get pasteHint =>
      'Paste one or more balance messages, separated by a blank line.';

  @override
  String get readMessages => 'Read';

  @override
  String pasteResult(int added, int skipped) {
    return 'Got $added · skipped $skipped duplicates or non-transactions';
  }

  @override
  String get confirm => 'Save';

  @override
  String get dismiss => 'Skip';

  @override
  String get confirmAll => 'Save all';

  @override
  String get pendingEmpty =>
      'Nothing to confirm. Copy a balance message from SMS or your bank app and paste it here.';

  @override
  String get pendingPrivacy =>
      'Messages are read on this phone only. Account numbers and the full text are not stored.';

  @override
  String get clipboardEmpty => 'Clipboard is empty';

  @override
  String budgetNudge(String name, int pct) {
    return 'Saved · $name has used $pct% of this month\'s limit';
  }
}
