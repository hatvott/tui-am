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
  String get lockUseBiometric => 'Use fingerprint or face unlock';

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
      'Used when fingerprint or face unlock is unavailable. Remember it.';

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
  String get discardTitle => 'Discard this entry?';

  @override
  String get discardYes => 'Discard';

  @override
  String get discardKeep => 'Keep editing';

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
  String statsShiftUp(String name, int pct) {
    return '$name up $pct% vs the 3-month average';
  }

  @override
  String statsShiftDown(String name, int pct) {
    return '$name down $pct% vs the 3-month average';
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
  String pasteSimilar(int count) {
    return '$count look like existing entries (same amount, within 3 hours): check before accepting';
  }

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

  @override
  String get netWorthLabel => 'Net worth (from what you entered)';

  @override
  String netWorthParts(String a, String d, String l, String b) {
    return 'Assets $a · Savings $d · Lent $l · Debt $b';
  }

  @override
  String get emergencyFund => 'Emergency fund';

  @override
  String emergencyMonths(String months) {
    return '$months / 6 months of spending';
  }

  @override
  String emergencyHint(String amount) {
    return 'Aim for 3–6 months of spending. Average over the last 3 months: $amount/month.';
  }

  @override
  String get goalsTitle => 'Goals, emergency fund';

  @override
  String get addGoal => 'Add goal';

  @override
  String get goalName => 'Goal name';

  @override
  String get goalTarget => 'Target amount';

  @override
  String get goalSaved => 'Saved so far';

  @override
  String get addMoney => 'Add money';

  @override
  String get withdraw => 'Take out';

  @override
  String goalProgress(String saved, String target) {
    return '$saved / $target';
  }

  @override
  String get setAsEmergency => 'This is the emergency fund';

  @override
  String get goalsEmpty =>
      'Set goals like a motorbike, school fees, a trip, or an emergency fund.';

  @override
  String get assetsTitle => 'Gold, land';

  @override
  String get addAsset => 'Add asset';

  @override
  String get assetGoldType => 'Gold';

  @override
  String get assetLandType => 'Land, house';

  @override
  String get assetOtherType => 'Other';

  @override
  String get assetName => 'Name (e.g. 24k ring)';

  @override
  String get quantity => 'Quantity';

  @override
  String get unitChi => 'chi';

  @override
  String get unitLuong => 'tael';

  @override
  String unitPricePer(String unit) {
    return 'Current price per $unit';
  }

  @override
  String get currentValue => 'Current value';

  @override
  String get costLabel => 'Total purchase cost (for gain/loss)';

  @override
  String get updateGoldPrice => 'Update gold price';

  @override
  String profit(String amount) {
    return 'Gain $amount';
  }

  @override
  String loss(String amount) {
    return 'Loss $amount';
  }

  @override
  String priceAsOf(String date) {
    return 'Price you entered on $date';
  }

  @override
  String get assetsEmpty =>
      'Add gold, land or a house to see your family\'s net worth.';

  @override
  String get sold => 'Sold, remove';

  @override
  String get depositsTitle => 'Savings deposits';

  @override
  String get addDeposit => 'Add deposit';

  @override
  String get bankLabel => 'Bank';

  @override
  String get principalLabel => 'Amount deposited';

  @override
  String get rateLabel => 'Interest rate (%/year)';

  @override
  String get termLabel => 'Term (months)';

  @override
  String get startLabel => 'Start date';

  @override
  String maturityOn(String date) {
    return 'Matures $date';
  }

  @override
  String interestAtMaturity(String amount) {
    return 'Expected interest $amount';
  }

  @override
  String get closeDeposit => 'Close';

  @override
  String get closedTag => 'Closed';

  @override
  String daysLeftCount(int days) {
    return '$days days left';
  }

  @override
  String get depositsEmpty =>
      'Add a deposit to track its maturity date and expected interest.';

  @override
  String get loansTitle => 'Loans';

  @override
  String get addLoan => 'Add loan';

  @override
  String get lentLabel => 'I lent';

  @override
  String get borrowedLabel => 'I borrowed';

  @override
  String get personLabel => 'Person';

  @override
  String get dueLabel => 'Due date';

  @override
  String get noDue => 'No due date';

  @override
  String toCollect(String amount) {
    return 'To collect $amount';
  }

  @override
  String toPay(String amount) {
    return 'To pay $amount';
  }

  @override
  String get addPayment => 'Record payment';

  @override
  String get paidTag => 'Settled';

  @override
  String remainingOf(String remaining, String total) {
    return '$remaining left of $total';
  }

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get overdue => 'Overdue';

  @override
  String get loansEmpty =>
      'Record money lent or borrowed so nothing is forgotten.';

  @override
  String get loansNote => 'Loans are not counted in monthly income/spending.';

  @override
  String get giftsTitle => 'Weddings & funerals';

  @override
  String get addGift => 'Add entry';

  @override
  String get giftGiven => 'I gave';

  @override
  String get giftReceived => 'I received';

  @override
  String get eventWedding => 'Wedding';

  @override
  String get eventFuneral => 'Funeral';

  @override
  String get eventNewborn => 'Baby\'s first month';

  @override
  String get eventHousewarming => 'Housewarming';

  @override
  String get eventBirthday => 'Birthday';

  @override
  String get eventOther => 'Other';

  @override
  String lastTimeFrom(String person, String amount, String date) {
    return 'Last time $person gave you $amount ($date)';
  }

  @override
  String get alsoRecord => 'Also record as income/spending';

  @override
  String giftsSummary(int received, int given) {
    return 'Received $received · gave $given';
  }

  @override
  String get giftsEmpty =>
      'Record gifts given and received so you know what to give back.';

  @override
  String get searchByName => 'Search by name';

  @override
  String get dateLabel => 'Date';

  @override
  String depositLine(String rate, String term, String date) {
    return '$rate%/yr · $term months · from $date';
  }

  @override
  String get budgetsShort => 'Limits';

  @override
  String get backupTitle => 'Backup, restore';

  @override
  String get backupIntro =>
      'The backup file is encrypted with a password you choose. You decide where to keep it. Without the password the file cannot be opened.';

  @override
  String get backupPassword => 'File password (at least 6 characters)';

  @override
  String get backupPassword2 => 'Repeat password';

  @override
  String get createBackup => 'Create and share backup';

  @override
  String lastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String get neverBackup => 'No backup yet';

  @override
  String get restoreTitle => 'Restore from file';

  @override
  String get restorePick => 'Choose backup file';

  @override
  String get restorePasswordAsk => 'File password';

  @override
  String restoreConfirm(int count, String date) {
    return 'The file has $count entries, latest on $date. All data on this phone will be replaced.';
  }

  @override
  String get restoreDo => 'Restore';

  @override
  String get restoreDone => 'Data restored';

  @override
  String get errWrongPassword => 'Wrong password or damaged file';

  @override
  String get errNotBackup => 'This is not a Túi Ấm backup';

  @override
  String get errNewer =>
      'This file is from a newer Túi Ấm. Update the app and try again.';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get backupReminder =>
      'It\'s been a while since your last backup. Make one so you don\'t lose data.';

  @override
  String get backupNow => 'Back up now';

  @override
  String get shareFamily =>
      'Share with family: send the file and tell them the password separately; they choose Restore from file.';

  @override
  String get dataTitle => 'Your data';

  @override
  String get dataOnDevice => 'On this phone only';

  @override
  String get dataPoints =>
      '• Data is stored on this phone, encrypted with a key unique to this device.\n• No account, no server of ours, none of your data is sent out.\n• The network is used only if you turn on \"Auto-update gold price\" (off by default): it downloads a shared price list and sends nothing of yours. The batdongsan.com button only opens the browser.\n• Turn on airplane mode and try it: everything works except gold price updates, buying Premium or support.\n• Files leave the phone only when you tap share: backups are encrypted with your password; Excel/PDF reports are readable, so send them to the right person.';

  @override
  String dataCounts(int tx, int cats) {
    return '$tx entries · $cats categories';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'Túi Ấm helps families record spending quickly, know what\'s left this month and watch savings grow.';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get landCompare => 'Compare listing prices on batdongsan.com';

  @override
  String get landCompareSub =>
      'Opens your browser; listing prices are asking prices, not sale prices.';

  @override
  String get licenses => 'Open-source licences';

  @override
  String goldNow(String amount) {
    return 'SJC gold today: $amount/tael (shop buy price)';
  }

  @override
  String goldAsOf(String date, String source) {
    return 'Price of $date · source $source';
  }

  @override
  String goldGain(String text) {
    return 'Gold you hold: $text';
  }

  @override
  String get priceDisclaimer =>
      'Gold price updates itself if you turn it on in Settings; other prices are what you enter. For reference only.';

  @override
  String get goldAuto => 'Auto-update gold price';

  @override
  String get goldAutoSub =>
      'Downloads the SJC gold price daily (none of your data is sent). Off = the app never uses the network.';

  @override
  String get exportHint =>
      'Pick a period, then a format. The file is made on this phone; you choose where to save or send it.';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodThisYear => 'This year';

  @override
  String get periodLastYear => 'Last year';

  @override
  String exportPreview(int count, String income, String expense) {
    return '$count entries · In $income · Out $expense';
  }

  @override
  String get exportExcel => 'Export Excel';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportEmpty => 'No entries in this period';

  @override
  String get premiumTitle => 'Premium & support';

  @override
  String get premiumName => 'Túi Ấm Premium';

  @override
  String get premiumPoints =>
      '• Excel and PDF reports by month or year\n• Pay once, keep forever, no subscription\n• Logging, stats and backup stay free';

  @override
  String premiumBuy(String price) {
    return 'Buy $price';
  }

  @override
  String get premiumOwned => 'You have Premium. Thank you!';

  @override
  String get premiumLocked => 'Premium feature';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get storeUnavailable =>
      'Could not reach the app store. Check your connection and try again.';

  @override
  String get donateTitle => 'Support the maker';

  @override
  String get donateBody =>
      'Túi Ấm is free with no ads. If it helps, you can buy the maker a coffee. Support does not unlock extra features.';

  @override
  String get thanksDonate => 'Thank you for your support!';

  @override
  String get premiumUnlocked => 'Premium unlocked. Thank you!';

  @override
  String get purchaseFailed => 'Purchase did not go through';

  @override
  String get purchasePending => 'Purchase is pending';

  @override
  String get devUnlock => 'Unlock Premium for testing (dev build only)';

  @override
  String get reportTitle => 'Income & spending report';

  @override
  String get reportSummary => 'Summary';

  @override
  String get reportTransactions => 'Entries';

  @override
  String get reportByMonth => 'By month';

  @override
  String get reportByCategory => 'Spending by group';

  @override
  String get colDate => 'Date';

  @override
  String get colType => 'Type';

  @override
  String get colCategory => 'Group';

  @override
  String get colAmount => 'Amount';

  @override
  String get colNote => 'Note';

  @override
  String get colShare => 'Share';

  @override
  String get colMonth => 'Month';

  @override
  String get reportNet => 'Left';

  @override
  String get reportGenerated => 'Made on';

  @override
  String get reportFooter => 'Túi Ấm · data stays on this phone';

  @override
  String get iosAutoTitle => 'Auto-add on new message (iPhone)';

  @override
  String get iosAutoIntro =>
      'Use the Shortcuts app Automation so every bank message creates a pending item. Messages are handled on this phone and never sent anywhere.';

  @override
  String get iosAutoStep1 => 'Open Shortcuts, go to the Automation tab, tap +.';

  @override
  String get iosAutoStep2 =>
      'Choose “Message” and enter your bank as the sender (for example Vietcombank).';

  @override
  String get iosAutoStep3 =>
      'Choose “Run Immediately”, then add the Túi Ấm action ”Add bank message” and pass it the ”Message content”.';

  @override
  String get iosAutoStep4 =>
      'Send a test message: a new item appears in Pending. Túi Ấm never books it on its own; you still tap Save or Discard.';

  @override
  String get iosAutoNote =>
      'Only SMS can be read. iPhone does not let apps read bank app notifications; use Paste or Share instead.';

  @override
  String get iosAutoOpen => 'Open Shortcuts';

  @override
  String get notifTitle => 'Auto-add from bank notifications';

  @override
  String get notifStep1 =>
      '1. What it does: Túi Ấm reads notifications from the bank apps you choose, on this phone only, and only creates pending items. It never books on its own and sends nothing out.';

  @override
  String get notifStep2 =>
      '2. Consent: bank notifications may contain sensitive data. You allow Túi Ấm to read the apps in step 3; turn the switch off any time to withdraw.';

  @override
  String get notifStep3 => '3. Pick the bank apps to read';

  @override
  String get notifStep4 =>
      '4. Permission: tap the button below, find Túi Ấm in the list and turn it on.';

  @override
  String get notifStep5 =>
      '5. Check: ask your bank for a small transaction; a new item shows up in Pending.';

  @override
  String get notifConsent =>
      'I allow Túi Ấm to read notifications from the chosen apps';

  @override
  String get notifGrant => 'Open notification access settings';

  @override
  String get notifPkgHint =>
      'App ids, comma separated (for example com.vcb.app)';
}
