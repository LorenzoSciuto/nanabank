import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../core/theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/wallet.dart';
import 'movement_dialog.dart';

/// Balance, rate and the add / deduct buttons at the top of a wallet.
class WalletOverview extends ConsumerWidget {
  const WalletOverview({super.key, required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                onPressed: () =>
                    showMovementDialog(context, ref, wallet, deduct: false),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l.addMoney),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    showMovementDialog(context, ref, wallet, deduct: true),
                icon: const Icon(Icons.remove, size: 18),
                label: Text(l.deductMoney),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
