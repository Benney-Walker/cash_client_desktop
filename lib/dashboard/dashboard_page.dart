import 'package:flutter/material.dart';

import '../branches/branch_api.dart';
import 'dashboard_api.dart';
import 'dashboard_page_state.dart';
import 'dashboard_target.dart';

export 'dashboard_target.dart';

/// The dashboard (layout D3, content D-C, owner decisions 24 November 2026):
/// a gradient headline with the period's deposits and withdrawals and how
/// much is waiting; cards with the waiting counts, each opening its page;
/// and two sections, the period's totals by type and the loan portfolio.
///
/// Every figure comes from an existing backend endpoint (there are no
/// dashboard endpoints), already limited to an Agent's branch. Each part
/// loads on its own, so one failure leaves the rest showing.
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.api,
    required this.branchApi,
    required this.staffName,
    required this.isAdministrator,
    required this.onOpen,
    this.scopeBranch,
    this.now = DateTime.now,
  });

  final DashboardApi api;
  final BranchApi branchApi;
  final String staffName;
  final bool isAdministrator;
  final ValueChanged<DashboardTarget> onOpen;

  /// An Agent's branch, for the "… branch only" chip (option B2).
  final String? scopeBranch;
  final DateTime Function() now;

  @override
  State<DashboardPage> createState() => DashboardPageState();
}
