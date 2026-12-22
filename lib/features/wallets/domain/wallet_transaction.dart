enum TransactionKind { manual, recurring, interest }

/// What the history page can narrow the movements down to.
enum TransactionFilter { all, deposits, deductions, interest, recurring }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.walletId,
    required this.amountCents,
    required this.reason,
    required this.kind,
    required this.createdAt,
  });

  final int id;
  final int walletId;

  /// Positive for deposits, negative for deductions.
  final int amountCents;
  final String reason;
  final TransactionKind kind;
  final DateTime createdAt;
}
