import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/section_title.dart';
import '../../../l10n/app_localizations.dart';
import 'wallet_providers.dart';
import 'widgets/async_body.dart';
import 'widgets/movement_dialog.dart';
import 'widgets/recurring_section.dart';
import 'widgets/transaction_list.dart';
import 'widgets/wallet_dialog.dart';

class WalletDetailPage extends ConsumerWidget {
  const WalletDetailPage({super.key, required this.walletId});
  final int walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    return AsyncBody(
      value: ref.watch(walletProvider(walletId)),
      builder: (wallet) => Scaffold(
        appBar: AppBar(
          title: Text(wallet.name),
          actions: [
            IconButton(
              tooltip: l.editWallet,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showWalletDialog(context, ref, wallet: wallet),
            ),
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, ref, wallet.name),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(l.balance.toUpperCase(), style: text.labelSmall),
            const SizedBox(height: 4),
            Text(
              formatCents(wallet.balanceCents, locale),
              style: text.displayMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l.interestPerYear(formatRate(wallet.annualRatePercent, locale)),
              style: text.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => showMovementDialog(
                      context,
                      ref,
                      walletId,
                      deduct: false,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l.addMoney),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showMovementDialog(
                      context,
                      ref,
                      walletId,
                      deduct: true,
                    ),
                    icon: const Icon(Icons.remove, size: 18),
                    label: Text(l.deductMoney),
                  ),
                ),
              ],
            ),
            RecurringSection(walletId: walletId),
            SectionTitle(l.history),
            TransactionList(walletId: walletId),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.deleteWalletConfirm(name)),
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
    await mutate(ref, (repo) => repo.deleteWallet(walletId));
  }
}
