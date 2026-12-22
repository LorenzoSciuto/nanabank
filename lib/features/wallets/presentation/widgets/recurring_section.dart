import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money.dart';
import '../../../../core/theme.dart';
import '../../../../core/widgets/ledger_row.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/recurring_rule.dart';
import '../wallet_providers.dart';
import 'async_body.dart';
import 'recurring_dialog.dart';

String periodLabel(AppLocalizations l, RecurrencePeriod p) =>
    p == RecurrencePeriod.weekly ? l.weekly : l.monthly;

class RecurringSection extends ConsumerWidget {
  const RecurringSection({super.key, required this.walletId});
  final int walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          l.recurring,
          action: TextButton.icon(
            onPressed: () => showRecurringDialog(context, ref, walletId),
            icon: const Icon(Icons.add, size: 16),
            label: Text(l.addMoney),
          ),
        ),
        AsyncBody(
          value: ref.watch(rulesProvider(walletId)),
          builder: (rules) => rules.isEmpty
              ? Text(l.noRecurring, style: const TextStyle(color: muted))
              : Column(
                  children: [
                    for (final r in rules)
                      LedgerRow(
                        icon: Icons.autorenew,
                        title: r.reason,
                        caption: l.nextPayment(
                          periodLabel(l, r.period),
                          DateFormat.yMMMd(locale).format(r.nextRunAt),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatCents(r.amountCents, locale),
                              style: const TextStyle(
                                fontFeatures: tabular,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              tooltip: l.delete,
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: muted,
                              ),
                              onPressed: () =>
                                  mutate(ref, (repo) => repo.deleteRule(r.id)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
