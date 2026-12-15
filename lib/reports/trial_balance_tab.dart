import 'package:flutter/material.dart';

import 'report_api.dart';
import 'trial_balance_tab_state.dart';

/// The trial balance: every general ledger account's totals and balance,
/// and whether debits equal credits.
class TrialBalanceTab extends StatefulWidget {
  const TrialBalanceTab({super.key, required this.api});

  final ReportApi api;

  @override
  State<TrialBalanceTab> createState() => TrialBalanceTabState();
}
