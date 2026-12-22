import '../domain/recurring_rule.dart';
import '../domain/wallet.dart';
import '../domain/wallet_transaction.dart';

typedef Row = Map<String, Object?>;

DateTime _date(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms! as int);

Wallet walletFromRow(Row r) => Wallet(
  id: r['id']! as int,
  name: r['name']! as String,
  annualRatePercent: (r['annual_rate']! as num).toDouble(),
  balanceCents: r['balance_cents']! as int,
  nextInterestAt: _date(r['next_interest_at']),
);

WalletTransaction transactionFromRow(Row r) => WalletTransaction(
  id: r['id']! as int,
  walletId: r['wallet_id']! as int,
  amountCents: r['amount_cents']! as int,
  reason: r['reason']! as String,
  kind: TransactionKind.values.byName(r['kind']! as String),
  createdAt: _date(r['created_at']),
);

RecurringRule ruleFromRow(Row r) => RecurringRule(
  id: r['id']! as int,
  walletId: r['wallet_id']! as int,
  amountCents: r['amount_cents']! as int,
  reason: r['reason']! as String,
  period: RecurrencePeriod.values.byName(r['period']! as String),
  nextRunAt: _date(r['next_run_at']),
);
