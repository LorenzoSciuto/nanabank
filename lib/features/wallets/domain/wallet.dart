class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.annualRatePercent,
    required this.balanceCents,
    required this.nextInterestAt,
  });

  final int id;
  final String name;

  /// Yearly rate, paid in twelve monthly instalments.
  final double annualRatePercent;
  final int balanceCents;
  final DateTime nextInterestAt;
}
