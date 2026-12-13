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
}
