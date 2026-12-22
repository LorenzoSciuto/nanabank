import 'package:flutter_test/flutter_test.dart';
import 'package:nanabank/features/wallets/domain/accrual.dart';
import 'package:nanabank/features/wallets/domain/recurring_rule.dart';
import 'package:nanabank/features/wallets/domain/wallet.dart';
import 'package:nanabank/features/wallets/domain/wallet_transaction.dart';

Wallet wallet(int cents, double rate, DateTime nextInterest) => Wallet(
  id: 1,
  name: 'w',
  annualRatePercent: rate,
  balanceCents: cents,
  nextInterestAt: nextInterest,
);

void main() {
  test('addMonths clamps to the last day of the month', () {
    expect(addMonths(DateTime(2027, 1, 31), 1), DateTime(2027, 2, 28));
    expect(addMonths(DateTime(2027, 12, 15), 1), DateTime(2028, 1, 15));
  });

  test('monthly interest is a twelfth of the yearly rate', () {
    expect(monthlyInterestCents(12000, 12), 120);
    expect(monthlyInterestCents(0, 12), 0);
  });

  test('nothing due leaves the wallet untouched', () {
    final r = accrue(
      wallet(1000, 5, DateTime(2027, 2, 1)),
      [],
      DateTime(2027, 1, 15),
    );
    expect(r.events, isEmpty);
    expect(r.balanceCents, 1000);
  });

  test('missed months compound in date order with recurring deposits', () {
    final rule = RecurringRule(
      id: 7,
      walletId: 1,
      amountCents: 1000,
      reason: 'pocket money',
      period: RecurrencePeriod.monthly,
      nextRunAt: DateTime(2027, 1, 1),
    );
    // 12% a year = 1% a month; interest and deposit both on the 1st.
    final r = accrue(wallet(10000, 12, DateTime(2027, 1, 1)), [
      rule,
    ], DateTime(2027, 2, 15));
    expect(r.events.map((e) => (e.kind, e.amountCents)), [
      (TransactionKind.recurring, 1000), // 11000
      (TransactionKind.interest, 110), // 11110
      (TransactionKind.recurring, 1000), // 12110
      (TransactionKind.interest, 121), // 12231
    ]);
    expect(r.balanceCents, 12231);
    expect(r.nextInterestAt, DateTime(2027, 3, 1));
    expect(r.ruleNextRuns[7], DateTime(2027, 3, 1));
  });

  test('weekly rule runs every seven days', () {
    final rule = RecurringRule(
      id: 1,
      walletId: 1,
      amountCents: 500,
      reason: 'w',
      period: RecurrencePeriod.weekly,
      nextRunAt: DateTime(2027, 1, 1),
    );
    final r = accrue(wallet(0, 0, DateTime(2028, 1, 1)), [
      rule,
    ], DateTime(2027, 1, 22));
    expect(r.events.length, 4);
    expect(r.balanceCents, 2000);
    expect(r.ruleNextRuns[1], DateTime(2027, 1, 29));
  });
}
