import 'package:flutter/material.dart';

import '../approvals/approvals_page.dart';
import '../auth/auth_session.dart';
import '../branches/branches_page.dart';
import '../collectors/collectors_page.dart';
import '../dashboard/dashboard_page.dart';
import '../financial_settings/financial_settings_page.dart';
import '../loans/loans_page.dart';
import '../members/members_page.dart';
import '../reports/reports_page.dart';
import '../settings/settings_screen.dart';
import '../staff/staff_page.dart';
import '../submissions/submissions_page.dart';
import '../transactions/transactions_page.dart';
import 'app_section.dart';
import 'app_shell.dart';
import 'sidebar.dart';

/// The state of [AppShell].
class AppShellState extends State<AppShell> {
  AppSection _section = AppSection.dashboard;

  /// The Approvals tab to open, set when a dashboard card leads there.
  int _approvalsTab = 0;

  void _openFromDashboard(DashboardTarget target) {
    final (section, tab) = switch (target) {
      DashboardTarget.submissions => (AppSection.submissions, 0),
      DashboardTarget.idDocuments => (AppSection.approvals, 0),
      DashboardTarget.memberUpdates => (AppSection.approvals, 1),
      DashboardTarget.loanApplications => (AppSection.loans, 0),
      DashboardTarget.pendingMembers => (AppSection.members, 0),
    };
    setState(() {
      _section = section;
      _approvalsTab = tab;
    });
  }

  bool get _isManager =>
      widget.session.role == StaffRole.manager;

  List<AppSection> get _sections => AppSection.visibleTo(widget.session.role);

  String? get _branchName => widget.profile?.branchName;

  /// Agents' branch, for the "… branch only" chip on pages the backend
  /// limits to it (option B2). Null for Managers, who see every
  /// branch, and until the profile is read.
  String? get _scopeBranch => _isManager ? null : _branchName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(
        [widget.sidebar, if (widget.profile != null) widget.profile!],
      ),
      builder: (context, _) => _buildLayout(widget.sidebar.expanded),
    );
  }

  Widget _buildLayout(bool expanded) {
    final sections = _sections;
    // A section this role can't use (only possible if the session changed
    // underneath) falls back to the dashboard.
    final current =
        sections.contains(_section) ? _section : AppSection.dashboard;
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sidebar(
            key: const Key('shell.sidebar'),
            expanded: expanded,
            sections: sections,
            selected: current,
            onSelect: (section) => setState(() {
              _section = section;
              _approvalsTab = 0;
            }),
            onToggle: widget.sidebar.toggle,
            creditUnionName: widget.creditUnionName,
            staffName: widget.session.staffName,
            roleLabel: widget.session.role?.label ?? '',
          ),
          Expanded(child: _page(current)),
        ],
      ),
    );
  }

  Widget _page(AppSection section) => switch (section) {
        AppSection.members => MembersPage(
            api: widget.apis.members,
            branchApi: widget.apis.branches,
            staffId: widget.session.staffId,
            approvalApi: widget.apis.approvals,
            reportApi: widget.apis.reports,
            isManager: _isManager,
          ),
        AppSection.reports => ReportsPage(
            api: widget.apis.reports,
            branchApi: widget.apis.branches,
            isManager: _isManager,
            scopeBranch: _scopeBranch,
          ),
        AppSection.loans => LoansPage(
            api: widget.apis.loans,
            memberApi: widget.apis.members,
            isManager: _isManager,
            scopeBranch: _scopeBranch,
          ),
        AppSection.approvals => ApprovalsPage(
            key: ValueKey('approvals-$_approvalsTab'),
            api: widget.apis.approvals,
            isManager: _isManager,
            initialTab: _approvalsTab,
          ),
        AppSection.collectors => CollectorsPage(
            api: widget.apis.collectors,
            staffApi: widget.apis.staff,
            scopeBranch: _scopeBranch,
            showTiles: widget.showMapTiles,
          ),
        AppSection.dashboard => DashboardPage(
            api: widget.apis.dashboard,
            branchApi: widget.apis.branches,
            staffName: widget.session.staffName,
            isManager: _isManager,
            scopeBranch: _scopeBranch,
            onOpen: _openFromDashboard,
          ),
        AppSection.transactions => TransactionsPage(
            api: widget.apis.transactions,
            memberApi: widget.apis.members,
            staffId: widget.session.staffId,
            creditUnionName: widget.creditUnionName,
          ),
        AppSection.submissions => SubmissionsPage(
            api: widget.apis.submissions,
            scopeBranch: _scopeBranch,
          ),
        AppSection.staff => StaffPage(
            session: widget.session,
            api: widget.apis.staff,
            branchApi: widget.apis.branches,
            scopeBranch: _scopeBranch,
          ),
        AppSection.branches => BranchesPage(api: widget.apis.branches),
        AppSection.financialSettings => FinancialSettingsPage(
            api: widget.apis.financialSettings,
            loanApi: widget.apis.loans,
          ),
        AppSection.settings => SettingsScreen(
            session: widget.session,
            branchName: _branchName,
            onSignOut: widget.onSignOut,
            theme: widget.theme,
            sidebar: widget.sidebar,
            appInfo: widget.appInfo,
          ),
      };
}
