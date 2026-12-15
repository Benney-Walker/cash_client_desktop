import 'package:flutter/material.dart';

import '../common/step_flow.dart';
import 'report_api.dart';
import 'report_section.dart';
import 'report_table.dart';
import 'trial_balance_tab.dart';

/// The state of [TrialBalanceTab]: loads the trial balance.
class TrialBalanceTabState extends State<TrialBalanceTab> {
  TrialBalance? _tb;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final tb = await widget.api.trialBalance();
      if (mounted) setState(() => _tb = tb);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tb = _tb;
    final error = _error;
    if (tb == null) {
      return Align(
        alignment: Alignment.topLeft,
        child: error == null
            ? const CircularProgressIndicator()
            : ErrorBanner(
                key: const Key('trialBalance.error'),
                message: reportErrorMessage(error),
                actionLabel: 'Try again',
                onAction: _load,
              ),
      );
    }
    return ListView(
      key: const Key('trialBalance.view'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Row(
          children: [
            tb.balanced
                ? const StatusPill(
                    key: Key('trialBalance.balanced'),
                    label: 'Debits equal credits',
                    tone: StatusTone.success,
                  )
                : const StatusPill(
                    key: Key('trialBalance.unbalanced'),
                    label: "Debits and credits don't match: tell the backend team",
                    tone: StatusTone.danger,
                  ),
            const Spacer(),
            IconButton.outlined(
              key: const Key('trialBalance.refresh'),
              tooltip: 'Refresh',
              onPressed: _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ReportSection(
          title: 'General ledger accounts',
          child: ReportTable(
            keyPrefix: 'trialBalance',
            columns: const ['Code', 'Account', 'Category', 'Debits', 'Credits', 'Balance'],
            numeric: const {3, 4, 5},
            rows: [
              for (final l in tb.lines)
                [
                  l.accountCode,
                  l.name,
                  l.category ?? '—',
                  l.totalDebits.plain,
                  l.totalCredits.plain,
                  l.balance.plain,
                ],
              ['', 'Total', '', tb.totalDebits.plain, tb.totalCredits.plain, ''],
            ],
          ),
        ),
      ],
    );
  }
}
