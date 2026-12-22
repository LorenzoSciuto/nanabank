import 'package:sqflite/sqflite.dart';

import '../domain/accrual.dart';
import '../domain/recurring_rule.dart';
import '../domain/wallet.dart';
import '../domain/wallet_repository.dart';
import '../domain/wallet_transaction.dart';
import 'row_mappers.dart';

class SqfliteWalletRepository implements WalletRepository {
  SqfliteWalletRepository(this._db);
  final Database _db;

  @override
  Future<List<Wallet>> wallets() async => (await _db.query(
    'wallets',
    orderBy: 'name COLLATE NOCASE',
  )).map(walletFromRow).toList();

  @override
  Future<Wallet> wallet(int id) => _wallet(_db, id);

  Future<Wallet> _wallet(DatabaseExecutor db, int id) async => walletFromRow(
    (await db.query('wallets', where: 'id = ?', whereArgs: [id])).single,
  );

  @override
  Future<void> createWallet(String name, double annualRatePercent) =>
      _db.insert('wallets', {
        'name': name,
        'annual_rate': annualRatePercent,
        'next_interest_at': addMonths(DateTime.now(), 1).millisecondsSinceEpoch,
      });

  @override
  Future<void> updateWallet(int id, String name, double annualRatePercent) =>
      _db.update(
        'wallets',
        {'name': name, 'annual_rate': annualRatePercent},
        where: 'id = ?',
        whereArgs: [id],
      );

  @override
  Future<void> deleteWallet(int id) =>
      _db.delete('wallets', where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<WalletTransaction>> transactions(
    int walletId, {
    String search = '',
    TransactionFilter filter = TransactionFilter.all,
    int? limit,
  }) async {
    final where = ['wallet_id = ?'];
    final args = <Object?>[walletId];
    final kindClause = switch (filter) {
      TransactionFilter.all => null,
      TransactionFilter.deposits => "kind = 'manual' AND amount_cents > 0",
      TransactionFilter.deductions => 'amount_cents < 0',
      TransactionFilter.interest => "kind = 'interest'",
      TransactionFilter.recurring => "kind = 'recurring'",
    };
    if (kindClause != null) where.add(kindClause);
    if (search.trim().isNotEmpty) {
      where.add(r"reason LIKE ? ESCAPE '\'");
      args.add(_containsPattern(search.trim()));
    }
    final rows = await _db.query(
      'transactions',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
    );
    return rows.map(transactionFromRow).toList();
  }

  @override
  Future<void> addMovement(int walletId, int amountCents, String reason) =>
      _db.transaction((txn) async {
        final wallet = await _wallet(txn, walletId);
        final balance = wallet.balanceCents + amountCents;
        if (balance < 0) throw InsufficientFundsException();
        await _insertTransaction(
          txn,
          walletId,
          amountCents,
          reason,
          TransactionKind.manual,
          DateTime.now(),
        );
        await _setBalance(txn, walletId, balance, wallet.nextInterestAt);
      });

  @override
  Future<List<RecurringRule>> rules(int walletId) async => (await _db.query(
    'recurring_rules',
    where: 'wallet_id = ?',
    whereArgs: [walletId],
    orderBy: 'id',
  )).map(ruleFromRow).toList();

  @override
  Future<void> createRule(
    int walletId,
    int amountCents,
    String reason,
    RecurrencePeriod period,
    DateTime firstRunAt,
  ) => _db.insert('recurring_rules', {
    'wallet_id': walletId,
    'amount_cents': amountCents,
    'reason': reason,
    'period': period.name,
    'next_run_at': firstRunAt.millisecondsSinceEpoch,
  });

  @override
  Future<void> deleteRule(int id) =>
      _db.delete('recurring_rules', where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> catchUp(DateTime now) => _db.transaction((txn) async {
    final wallets = (await txn.query('wallets')).map(walletFromRow);
    for (final wallet in wallets) {
      final rules = (await txn.query(
        'recurring_rules',
        where: 'wallet_id = ?',
        whereArgs: [wallet.id],
      )).map(ruleFromRow).toList();
      final result = accrue(wallet, rules, now);
      for (final e in result.events) {
        await _insertTransaction(
          txn,
          wallet.id,
          e.amountCents,
          e.reason,
          e.kind,
          e.at,
        );
      }
      await _setBalance(
        txn,
        wallet.id,
        result.balanceCents,
        result.nextInterestAt,
      );
      for (final entry in result.ruleNextRuns.entries) {
        await txn.update(
          'recurring_rules',
          {'next_run_at': entry.value.millisecondsSinceEpoch},
          where: 'id = ?',
          whereArgs: [entry.key],
        );
      }
    }
  });

  Future<void> _insertTransaction(
    DatabaseExecutor db,
    int walletId,
    int amountCents,
    String reason,
    TransactionKind kind,
    DateTime at,
  ) => db.insert('transactions', {
    'wallet_id': walletId,
    'amount_cents': amountCents,
    'reason': reason,
    'kind': kind.name,
    'created_at': at.millisecondsSinceEpoch,
  });

  Future<void> _setBalance(
    DatabaseExecutor db,
    int walletId,
    int balance,
    DateTime nextInterestAt,
  ) => db.update(
    'wallets',
    {
      'balance_cents': balance,
      'next_interest_at': nextInterestAt.millisecondsSinceEpoch,
    },
    where: 'id = ?',
    whereArgs: [walletId],
  );

  /// LIKE pattern matching [text] anywhere, with its wildcards escaped.
  static String _containsPattern(String text) =>
      '%${text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';
}
