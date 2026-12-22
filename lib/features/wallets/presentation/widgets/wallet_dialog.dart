import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/wallet.dart';
import '../wallet_providers.dart';

/// Creates a wallet, or edits [wallet] when given.
Future<void> showWalletDialog(
  BuildContext context,
  WidgetRef ref, {
  Wallet? wallet,
}) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: wallet?.name);
  final rate = TextEditingController(
    text: formatRate(wallet?.annualRatePercent ?? 0, locale),
  );

  Future<void> save(BuildContext dialogContext) async {
    if (!formKey.currentState!.validate()) return;
    final n = name.text.trim();
    final r = parseRate(rate.text)!;
    await mutate(
      ref,
      (repo) => wallet == null
          ? repo.createWallet(n, r)
          : repo.updateWallet(wallet.id, n, r),
    );
    if (dialogContext.mounted) Navigator.pop(dialogContext);
  }

  return showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(wallet == null ? l.newWallet : l.editWallet),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: name,
              autofocus: true,
              decoration: InputDecoration(labelText: l.name),
              validator: (v) => v!.trim().isEmpty ? l.required : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: rate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l.annualInterest),
              validator: (v) => parseRate(v!) == null ? l.invalidRate : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l.cancel),
        ),
        TextButton(onPressed: () => save(dialogContext), child: Text(l.save)),
      ],
    ),
  );
}
