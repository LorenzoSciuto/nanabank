// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'nanabank';

  @override
  String get wallets => 'Wallets';

  @override
  String get noWallets => 'No wallets yet. Create the first one.';

  @override
  String get newWallet => 'New wallet';

  @override
  String get editWallet => 'Edit wallet';

  @override
  String get name => 'Name';

  @override
  String get annualInterest => 'Annual interest %';

  @override
  String interestPerYear(String rate) {
    return '$rate% per year, paid monthly';
  }

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String deleteWalletConfirm(String name) {
    return 'Delete \"$name\" and all its history?';
  }

  @override
  String get addMoney => 'Add';

  @override
  String get deductMoney => 'Deduct';

  @override
  String get amount => 'Amount';

  @override
  String get reason => 'Reason';

  @override
  String get required => 'Required';

  @override
  String get invalidAmount => 'Enter a positive amount';

  @override
  String get invalidRate => 'Enter a rate between 0 and 100';

  @override
  String get insufficientFunds => 'Not enough money in this wallet';

  @override
  String get history => 'History';

  @override
  String get noTransactions => 'No movements yet';

  @override
  String get interest => 'Interest';

  @override
  String get recurring => 'Recurring deposits';

  @override
  String get noRecurring => 'None';

  @override
  String get newRecurring => 'New recurring deposit';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String firstPayment(String date) {
    return 'First payment: $date';
  }

  @override
  String nextPayment(String period, String date) {
    return '$period · next $date';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System';

  @override
  String get english => 'English';

  @override
  String get italian => 'Italiano';

  @override
  String get total => 'Total';

  @override
  String get balance => 'Balance';

  @override
  String get seeAll => 'See all';

  @override
  String get searchReason => 'Search by reason';

  @override
  String get filterAll => 'All';

  @override
  String get filterDeposits => 'Added';

  @override
  String get filterDeductions => 'Deducted';

  @override
  String get filterRecurring => 'Automatic';

  @override
  String get loadMore => 'Load more';

  @override
  String get noResults => 'No movements match';
}
