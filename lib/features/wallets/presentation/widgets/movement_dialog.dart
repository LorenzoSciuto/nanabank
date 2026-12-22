import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/wallet.dart';
import '../wallet_providers.dart';

/// Adds money to, or deducts it from, a wallet; both need a reason.
Future<void> showMovementDialog(
  BuildContext context,
  WidgetRef ref,
  Wallet wallet, {
  required bool deduct,
}) {
  final l = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final amount = TextEditingController();
  final reason = TextEditingController();

  Future<void> save(BuildContext dialogContext) async {
    if (!formKey.currentState!.validate()) return;
    final cents = parseCents(amount.text)!;
    await mutate(
      ref,
      (repo) => repo.addMovement(
        wallet.id,
        deduct ? -cents : cents,
        reason.text.trim(),
      ),
    );
    if (dialogContext.mounted) Navigator.pop(dialogContext);
  }

  // The balance can only drop through this dialog, so checking the shown one is
  // safe; the repository still refuses a negative balance.
  String? validateAmount(String? text) {
    final cents = parseCents(text!);
    if (cents == null) return l.invalidAmount;
    if (deduct && cents > wallet.balanceCents) return l.insufficientFunds;
    return null;
  }

  return showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(deduct ? l.deductMoney : l.addMoney),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l.amount, suffixText: '€'),
              validator: validateAmount,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: reason,
              decoration: InputDecoration(labelText: l.reason),
              validator: (v) => v!.trim().isEmpty ? l.required : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => save(dialogContext),
          child: Text(deduct ? l.deductMoney : l.addMoney),
        ),
      ],
    ),
  );
}
