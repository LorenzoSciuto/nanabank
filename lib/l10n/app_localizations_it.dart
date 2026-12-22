// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'nanabank';

  @override
  String get wallets => 'Salvadanai';

  @override
  String get noWallets => 'Ancora nessun salvadanaio. Crea il primo.';

  @override
  String get newWallet => 'Nuovo salvadanaio';

  @override
  String get editWallet => 'Modifica salvadanaio';

  @override
  String get name => 'Nome';

  @override
  String get annualInterest => 'Interesse annuo %';

  @override
  String interestPerYear(String rate) {
    return '$rate% all\'anno, pagato mensilmente';
  }

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String deleteWalletConfirm(String name) {
    return 'Eliminare \"$name\" e tutto il suo storico?';
  }

  @override
  String get addMoney => 'Aggiungi';

  @override
  String get deductMoney => 'Togli';

  @override
  String get amount => 'Importo';

  @override
  String get reason => 'Motivo';

  @override
  String get required => 'Obbligatorio';

  @override
  String get invalidAmount => 'Inserisci un importo positivo';

  @override
  String get invalidRate => 'Inserisci un tasso tra 0 e 100';

  @override
  String get insufficientFunds =>
      'Non ci sono abbastanza soldi in questo salvadanaio';

  @override
  String get history => 'Movimenti';

  @override
  String get noTransactions => 'Ancora nessun movimento';

  @override
  String get interest => 'Interessi';

  @override
  String get recurring => 'Versamenti automatici';

  @override
  String get noRecurring => 'Nessuno';

  @override
  String get newRecurring => 'Nuovo versamento automatico';

  @override
  String get weekly => 'Settimanale';

  @override
  String get monthly => 'Mensile';

  @override
  String firstPayment(String date) {
    return 'Primo versamento: $date';
  }

  @override
  String nextPayment(String period, String date) {
    return '$period · prossimo $date';
  }

  @override
  String get settings => 'Impostazioni';

  @override
  String get language => 'Lingua';

  @override
  String get systemLanguage => 'Sistema';

  @override
  String get english => 'English';

  @override
  String get italian => 'Italiano';

  @override
  String get total => 'Totale';

  @override
  String get balance => 'Saldo';

  @override
  String get seeAll => 'Vedi tutti';

  @override
  String get searchReason => 'Cerca per motivo';

  @override
  String get filterAll => 'Tutti';

  @override
  String get filterDeposits => 'Aggiunte';

  @override
  String get filterDeductions => 'Prelievi';

  @override
  String get filterRecurring => 'Automatici';

  @override
  String get loadMore => 'Carica altri';

  @override
  String get noResults => 'Nessun movimento trovato';
}
