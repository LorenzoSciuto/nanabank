enum RecurrencePeriod { weekly, monthly }

class RecurringRule {
  const RecurringRule({
    required this.id,
    required this.walletId,
    required this.amountCents,
    required this.reason,
    required this.period,
    required this.nextRunAt,
  });

  final int id;
  final int walletId;
  final int amountCents;
  final String reason;
  final RecurrencePeriod period;
  final DateTime nextRunAt;
}
