import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/wallet_transaction.dart';
import 'wallet_providers.dart';
import 'widgets/transaction_list.dart';

const _pageSize = 30;

String _filterLabel(AppLocalizations l, TransactionFilter f) => switch (f) {
  TransactionFilter.all => l.filterAll,
  TransactionFilter.deposits => l.filterDeposits,
  TransactionFilter.deductions => l.filterDeductions,
  TransactionFilter.interest => l.interest,
  TransactionFilter.recurring => l.filterRecurring,
};

/// Full history of a wallet: search by reason, filter by kind, paged.
class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key, required this.walletId});
  final int walletId;

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  var _search = '';
  var _filter = TransactionFilter.all;
  var _limit = _pageSize;
  List<WalletTransaction>? _shown;

  void _update(VoidCallback change) => setState(() {
    change();
    _limit = _pageSize;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(
      transactionsProvider((
        walletId: widget.walletId,
        search: _search,
        filter: _filter,
        limit: _limit,
      )),
    );
    // Keep the previous rows on screen while the next query loads.
    final items = _shown = value.value ?? _shown;
    return Scaffold(
      appBar: AppBar(title: Text(l.history)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: l.searchReason,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => _update(() => _search = v),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final f in TransactionFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        _filterLabel(l, f),
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: f == _filter ? Colors.white : Colors.black,
                        ),
                      ),
                      selected: f == _filter,
                      onSelected: (_) => _update(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: value.hasError
                ? Center(child: Text('${value.error}'))
                : items == null
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                ? Center(
                    child: Text(
                      l.noResults,
                      style: const TextStyle(color: muted),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      TransactionList(items: items),
                      if (items.length == _limit)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: OutlinedButton(
                            onPressed: () =>
                                setState(() => _limit += _pageSize),
                            child: Text(l.loadMore),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
