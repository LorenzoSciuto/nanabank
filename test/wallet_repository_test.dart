import 'package:flutter_test/flutter_test.dart';
import 'package:nanabank/core/database/app_database.dart';
import 'package:nanabank/features/wallets/data/sqflite_wallet_repository.dart';
import 'package:nanabank/features/wallets/domain/recurring_rule.dart';
import 'package:nanabank/features/wallets/domain/wallet_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late SqfliteWalletRepository repo;

  setUp(() async {
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onConfigure: configureDatabase,
        onCreate: (db, _) => createSchema(db),
      ),
    );
    repo = SqfliteWalletRepository(db);
  });

  test('add and deduct update balance and history', () async {
    await repo.createWallet('Savings', 3);
    final id = (await repo.wallets()).single.id;
    await repo.addMovement(id, 2000, 'birthday');
    await repo.addMovement(id, -500, 'toy');
    expect((await repo.wallet(id)).balanceCents, 1500);
    expect((await repo.transactions(id)).map((t) => t.reason), [
      'toy',
      'birthday',
    ]);
  });

  test('deducting more than the balance is refused', () async {
    await repo.createWallet('Savings', 0);
    final id = (await repo.wallets()).single.id;
    expect(
      () => repo.addMovement(id, -1, 'x'),
      throwsA(isA<InsufficientFundsException>()),
    );
  });

  test('catchUp applies due rules and advances them', () async {
    await repo.createWallet('Savings', 0);
    final id = (await repo.wallets()).single.id;
    final start = DateTime.now().subtract(const Duration(days: 15));
    await repo.createRule(id, 300, 'weekly', RecurrencePeriod.weekly, start);
    await repo.catchUp(DateTime.now());
    await repo.catchUp(DateTime.now()); // idempotent
    expect((await repo.wallet(id)).balanceCents, 900);
    expect(
      (await repo.rules(id)).single.nextRunAt.isAfter(DateTime.now()),
      true,
    );
  });

  test('deleting a wallet removes its history and rules', () async {
    await repo.createWallet('Savings', 0);
    final id = (await repo.wallets()).single.id;
    await repo.addMovement(id, 100, 'x');
    await repo.deleteWallet(id);
    expect(await repo.wallets(), isEmpty);
    expect(await repo.transactions(id), isEmpty);
  });
}
