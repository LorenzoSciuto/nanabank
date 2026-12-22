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

typedef TransactionQuery = ({
  int walletId,
  String search,
  TransactionFilter filter,
  int limit,
});

final transactionsProvider =
    FutureProvider.family<List<WalletTransaction>, TransactionQuery>(
      (ref, q) => ref
          .watch(walletRepositoryProvider)
          .transactions(
            q.walletId,
            search: q.search,
            filter: q.filter,
            limit: q.limit,
          ),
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
