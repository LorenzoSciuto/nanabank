import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/section_title.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/wallet.dart';
import '../domain/wallet_transaction.dart';
import 'transactions_page.dart';
import 'wallet_providers.dart';
import 'widgets/async_body.dart';
import 'widgets/recurring_section.dart';
import 'widgets/transaction_list.dart';
import 'widgets/wallet_dialog.dart';
import 'widgets/wallet_overview.dart';

/// Latest movements shown on the wallet page; the rest is in the history.
const _recentCount = 5;

class WalletDetailPage extends ConsumerWidget {
  const WalletDetailPage({super.key, required this.walletId});
  final int walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(walletProvider(walletId));
    final wallet = value.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(wallet?.name ?? ''),
        actions: [
          if (wallet != null) ...[
            IconButton(
              tooltip: l.editWallet,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showWalletDialog(context, ref, wallet: wallet),
            ),
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, ref, wallet),
            ),
          ],
        ],
      ),
      body: AsyncBody(
        value: value,
        builder: (wallet) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            WalletOverview(wallet: wallet),
            RecurringSection(walletId: walletId),
            SectionTitle(
              l.history,
              action: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TransactionsPage(walletId: walletId),
                  ),
                ),
                child: Text(l.seeAll),
              ),
            ),
            AsyncBody(
              value: ref.watch(
                transactionsProvider((
                  walletId: walletId,
                  search: '',
                  filter: TransactionFilter.all,
                  limit: _recentCount,
                )),
              ),
              builder: (items) => items.isEmpty
                  ? Text(l.noTransactions, style: const TextStyle(color: muted))
                  : TransactionList(items: items),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Wallet wallet,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.deleteWalletConfirm(wallet.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.pop(context);
    await mutate(ref, (repo) => repo.deleteWallet(wallet.id));
  }
}
