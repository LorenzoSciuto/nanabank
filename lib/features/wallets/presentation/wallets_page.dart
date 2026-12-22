import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/section_title.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/presentation/settings_page.dart';
import 'wallet_detail_page.dart';
import 'wallet_providers.dart';
import 'widgets/async_body.dart';
import 'widgets/wallet_card.dart';
import 'widgets/wallet_dialog.dart';

class WalletsPage extends ConsumerWidget {
  const WalletsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Image.asset('assets/logo/logo.png', height: 26),
            const SizedBox(width: 10),
            Text(l.appTitle),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showWalletDialog(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.newWallet),
      ),
      body: AsyncBody(
        value: ref.watch(walletsProvider),
        builder: (wallets) => wallets.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/logo/logo.png', height: 64),
                    const SizedBox(height: 20),
                    Text(
                      l.noWallets,
                      style: text.bodyLarge?.copyWith(color: muted),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                children: [
                  Text(l.total.toUpperCase(), style: text.labelSmall),
                  const SizedBox(height: 4),
                  Text(
                    formatCents(
                      wallets.fold(0, (sum, w) => sum + w.balanceCents),
                      locale,
                    ),
                    style: text.displaySmall,
                  ),
                  SectionTitle(l.wallets),
                  for (final w in wallets)
                    WalletCard(
                      wallet: w,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WalletDetailPage(walletId: w.id),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
