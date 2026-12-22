import 'dart:math';

import 'recurring_rule.dart';
import 'wallet.dart';
import 'wallet_transaction.dart';

class AccrualEvent {
  const AccrualEvent(this.at, this.amountCents, this.kind, this.reason);
  final DateTime at;
  final int amountCents;
  final TransactionKind kind;
  final String reason;
}

class AccrualResult {
  const AccrualResult(
    this.balanceCents,
    this.nextInterestAt,
    this.ruleNextRuns,
    this.events,
  );
  final int balanceCents;
  final DateTime nextInterestAt;
  final Map<int, DateTime> ruleNextRuns;
  final List<AccrualEvent> events;
}

/// Same day [n] months later, clamped to the month's last day.
// shortcut: a 31st clamped to the 28th stays on the 28th afterwards; store an anchor day if that matters.
DateTime addMonths(DateTime d, int n) {
  final lastDay = DateTime(d.year, d.month + n + 1, 0).day;
  return DateTime(d.year, d.month + n, min(d.day, lastDay), d.hour, d.minute);
}

DateTime nextRun(DateTime d, RecurrencePeriod p) => switch (p) {
  RecurrencePeriod.weekly => DateTime(
    d.year,
    d.month,
    d.day + 7,
    d.hour,
    d.minute,
  ),
  RecurrencePeriod.monthly => addMonths(d, 1),
};

/// One month of interest on a yearly rate, rounded to the cent.
int monthlyInterestCents(int balanceCents, double annualRatePercent) =>
    balanceCents <= 0 ? 0 : (balanceCents * annualRatePercent / 1200).round();

/// Replays, in date order, every interest payment and recurring deposit due
/// up to [now], so a wallet opened after months still gets compounding right.
AccrualResult accrue(Wallet wallet, List<RecurringRule> rules, DateTime now) {
  var balance = wallet.balanceCents;
  var interestAt = wallet.nextInterestAt;
  final runs = {for (final r in rules) r.id: r.nextRunAt};
  final events = <AccrualEvent>[];

  while (true) {
    RecurringRule? rule;
    for (final r in rules) {
      final at = runs[r.id]!;
      if (!at.isAfter(now) && (rule == null || at.isBefore(runs[rule.id]!))) {
        rule = r;
      }
    }
    final interestDue = !interestAt.isAfter(now);
    if (rule == null && !interestDue) break;

    // On the same instant the deposit goes first, so it earns interest.
    if (interestDue && (rule == null || interestAt.isBefore(runs[rule.id]!))) {
      final cents = monthlyInterestCents(balance, wallet.annualRatePercent);
      if (cents > 0) {
        balance += cents;
        events.add(
          AccrualEvent(interestAt, cents, TransactionKind.interest, ''),
        );
      }
      interestAt = addMonths(interestAt, 1);
    } else {
      final at = runs[rule!.id]!;
      balance += rule.amountCents;
      events.add(
        AccrualEvent(
          at,
          rule.amountCents,
          TransactionKind.recurring,
          rule.reason,
        ),
      );
      runs[rule.id] = nextRun(at, rule.period);
    }
  }
  return AccrualResult(balance, interestAt, runs, events);
}
