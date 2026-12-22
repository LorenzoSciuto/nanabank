import 'recurring_rule.dart';
import 'wallet.dart';
import 'wallet_transaction.dart';

class InsufficientFundsException implements Exception {}

abstract interface class WalletRepository {
  Future<List<Wallet>> wallets();
  Future<Wallet> wallet(int id);
  Future<void> createWallet(String name, double annualRatePercent);
  Future<void> updateWallet(int id, String name, double annualRatePercent);
  Future<void> deleteWallet(int id);

  /// Newest first. [search] matches the reason; [limit] caps the page size.
  Future<List<WalletTransaction>> transactions(
    int walletId, {
    String search = '',
    TransactionFilter filter = TransactionFilter.all,
    int? limit,
  });

  /// Throws [InsufficientFundsException] if a deduction exceeds the balance.
  Future<void> addMovement(int walletId, int amountCents, String reason);

  Future<List<RecurringRule>> rules(int walletId);
  Future<void> createRule(
    int walletId,
    int amountCents,
    String reason,
    RecurrencePeriod period,
    DateTime firstRunAt,
  );
  Future<void> deleteRule(int id);

  /// Applies every interest payment and recurring deposit due up to [now].
  Future<void> catchUp(DateTime now);
}
