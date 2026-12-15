import 'package:flutter/material.dart';

import '../common/list_detail_layout.dart';
import '../common/selectable_list_tile.dart';
import '../common/step_flow.dart';
import 'active_loans_tab.dart';
import 'loan_api.dart';
import 'loan_pane.dart';

/// The state of [ActiveLoansTab]: the portfolio and the chosen loan.
class ActiveLoansTabState extends State<ActiveLoansTab> {
  List<PortfolioLoan>? _loans;
  Object? _error;
  String? _selected;
  bool _overdueOnly = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final loans = await widget.api.activeLoans();
      if (mounted) setState(() => _loans = loans);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final loans = _loans;
    final error = _error;
    final selected = _selected;

    Widget list;
    if (loans == null && error == null) {
      list = const Center(child: CircularProgressIndicator());
    } else if (loans == null) {
      list = Column(
        key: const Key('activeLoans.error'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loanErrorMessage(error!),
              style: textTheme.bodyMedium?.copyWith(color: scheme.error)),
          TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    } else {
      final shown = _overdueOnly ? loans.where((l) => l.isOverdue).toList() : loans;
      list = ListView(
        children: [
          FilterChip(
            key: const Key('activeLoans.overdueOnly'),
            label: const Text('Overdue only'),
            selected: _overdueOnly,
            onSelected: (v) => setState(() => _overdueOnly = v),
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Text(
              _overdueOnly ? 'No loans are overdue.' : 'No active loans.',
              key: const Key('activeLoans.empty'),
              style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          for (final l in shown)
            SelectableListTile(
              key: Key('activeLoans.item.${l.loanId}'),
              title: l.memberName,
              subtitle: Text([
                '${l.outstanding} owed',
                l.productName,
                if (l.branchName != null) l.branchName!,
              ].join(' · ')),
              selected: l.loanId == selected,
              trailing: l.isOverdue
                  ? const StatusPill(label: 'Overdue', tone: StatusTone.danger)
                  : null,
              onTap: () => setState(() => _selected = l.loanId),
            ),
        ],
      );
    }

    return ListDetailLayout(
      list: list,
      detail: selected == null
          ? Align(
              key: const Key('activeLoans.nothingSelected'),
              alignment: Alignment.topLeft,
              child: Text(
                'Choose a loan on the left to see its installments.',
                style: textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            )
          : LoanPane(
              key: ValueKey(selected),
              api: widget.api,
              loanId: selected,
            ),
    );
  }
}
