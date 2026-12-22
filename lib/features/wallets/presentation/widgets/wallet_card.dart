import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../core/theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/wallet.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({super.key, required this.wallet, required this.onTap});
  final Wallet wallet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(border: Border.all(color: hairline)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wallet.name, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      l.interestPerYear(
                        formatRate(wallet.annualRatePercent, locale),
                      ),
                      style: text.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              Text(
                formatCents(wallet.balanceCents, locale),
                style: text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabular,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
