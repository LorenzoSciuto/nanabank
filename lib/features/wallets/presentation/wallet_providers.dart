import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/sqflite_wallet_repository.dart';
import '../domain/recurring_rule.dart';
import '../domain/wallet.dart';
import '../domain/wallet_repository.dart';
import '../domain/wallet_transaction.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => SqfliteWalletRepository(ref.watch(databaseProvider)),
);

final walletsProvider = FutureProvider<List<Wallet>>(
  (ref) => ref.watch(walletRepositoryProvider).wallets(),
);

final walletProvider = FutureProvider.family<Wallet, int>(
  (ref, id) => ref.watch(walletRepositoryProvider).wallet(id),
);

final transactionsProvider =
    FutureProvider.family<List<WalletTransaction>, int>(
      (ref, id) => ref.watch(walletRepositoryProvider).transactions(id),
    );

final rulesProvider = FutureProvider.family<List<RecurringRule>, int>(
  (ref, id) => ref.watch(walletRepositoryProvider).rules(id),
);

/// Runs a write, applies anything now due, then refreshes every wallet view.
Future<void> mutate(
  WidgetRef ref,
  Future<void> Function(WalletRepository repo) write,
) async {
  final repo = ref.read(walletRepositoryProvider);
  await write(repo);
  await repo.catchUp(DateTime.now());
  ref
    ..invalidate(walletsProvider)
    ..invalidate(walletProvider)
    ..invalidate(transactionsProvider)
    ..invalidate(rulesProvider);
}
