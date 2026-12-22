import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/wallet_repository.dart';
import '../wallet_providers.dart';

/// Adds money to, or deducts it from, a wallet; both need a reason.
Future<void> showMovementDialog(
  BuildContext context,
  WidgetRef ref,
  int walletId, {
  required bool deduct,
}) {
  final l = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final amount = TextEditingController();
  final reason = TextEditingController();

  Future<void> save(BuildContext dialogContext) async {
    if (!formKey.currentState!.validate()) return;
    final cents = parseCents(amount.text)!;
    try {
      await mutate(
        ref,
        (repo) => repo.addMovement(
          walletId,
          deduct ? -cents : cents,
          reason.text.trim(),
        ),
      );
      if (dialogContext.mounted) Navigator.pop(dialogContext);
    } on InsufficientFundsException {
      if (dialogContext.mounted) {
        ScaffoldMessenger.of(dialogContext)
            .showSnackBar(SnackBar(content: Text(l.insufficientFunds)));
      }
    }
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
              validator: (v) => parseCents(v!) == null ? l.invalidAmount : null,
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
