import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/recurring_rule.dart';
import '../wallet_providers.dart';
import 'recurring_section.dart';

/// Schedules an automatic weekly or monthly deposit.
Future<void> showRecurringDialog(
  BuildContext context,
  WidgetRef ref,
  int walletId,
) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final formKey = GlobalKey<FormState>();
  final amount = TextEditingController();
  final reason = TextEditingController();
  var period = RecurrencePeriod.weekly;
  final now = DateTime.now();
  var firstRun = DateTime(now.year, now.month, now.day);

  Future<void> save(BuildContext dialogContext) async {
    if (!formKey.currentState!.validate()) return;
    await mutate(
      ref,
      (repo) => repo.createRule(
        walletId,
        parseCents(amount.text)!,
        reason.text.trim(),
        period,
        firstRun,
      ),
    );
    if (dialogContext.mounted) Navigator.pop(dialogContext);
  }

  return showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        title: Text(l.newRecurring),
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
                decoration: InputDecoration(
                  labelText: l.amount,
                  suffixText: '€',
                ),
                validator: (v) =>
                    parseCents(v!) == null ? l.invalidAmount : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: reason,
                decoration: InputDecoration(labelText: l.reason),
                validator: (v) => v!.trim().isEmpty ? l.required : null,
              ),
              const SizedBox(height: 16),
              SegmentedButton<RecurrencePeriod>(
                showSelectedIcon: false,
                segments: [
                  for (final p in RecurrencePeriod.values)
                    ButtonSegment(value: p, label: Text(periodLabel(l, p))),
                ],
                selected: {period},
                onSelectionChanged: (s) => setState(() => period = s.single),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: dialogContext,
                    initialDate: firstRun,
                    firstDate: firstRun.subtract(const Duration(days: 365)),
                    lastDate: firstRun.add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => firstRun = picked);
                },
                child: Text(
                  l.firstPayment(DateFormat.yMMMd(locale).format(firstRun)),
                ),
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
    ),
  );
}
