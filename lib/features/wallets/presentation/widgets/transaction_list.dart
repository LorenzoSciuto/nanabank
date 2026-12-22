import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../core/theme.dart';
import '../../../../core/widgets/ledger_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/wallet_transaction.dart';
import '../wallet_providers.dart';
import 'async_body.dart';

IconData _icon(WalletTransaction t) => switch (t.kind) {
  TransactionKind.interest => Icons.percent,
  TransactionKind.recurring => Icons.autorenew,
  TransactionKind.manual =>
    t.amountCents > 0 ? Icons.south_west : Icons.north_east,
};

class TransactionList extends ConsumerWidget {
  const TransactionList({super.key, required this.walletId});
  final int walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return AsyncBody(
      value: ref.watch(transactionsProvider(walletId)),
      builder: (items) => items.isEmpty
          ? Text(l.noTransactions, style: const TextStyle(color: muted))
          : Column(
              children: [
                for (final t in items)
                  LedgerRow(
                    icon: _icon(t),
                    title: t.kind == TransactionKind.interest
                        ? l.interest
                        : t.reason,
                    caption: DateFormat.yMMMd(locale).format(t.createdAt),
                    trailing: Text(
                      '${t.amountCents > 0 ? '+' : '−'} '
                      '${formatCents(t.amountCents.abs(), locale)}',
                      style: TextStyle(
                        fontFeatures: tabular,
                        fontWeight: FontWeight.w600,
                        color: t.amountCents > 0 ? Colors.black : muted,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
