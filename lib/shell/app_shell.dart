import 'package:flutter/material.dart';

import '../api/apis.dart';
import '../approvals/approvals_page.dart';
import '../auth/auth_session.dart';
import '../auth/profile_controller.dart';
import '../branches/branches_page.dart';
import '../collectors/collectors_page.dart';
import '../config/app_config.dart';
import '../dashboard/dashboard_page.dart';
import '../loans/loans_page.dart';
import '../reports/reports_page.dart';
import '../members/members_page.dart';
import '../settings/app_info.dart';
import '../settings/settings_screen.dart';
import '../settings/theme_controller.dart';
import '../staff/staff_page.dart';
import '../submissions/submissions_page.dart';
import '../transactions/transactions_page.dart';
import 'app_section.dart';
import 'section_page.dart';
import 'sidebar.dart';
import 'sidebar_controller.dart';

/// The main window layout: the collapsible grouped sidebar (chosen design
/// 05 C) and the selected section's page beside it.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.session,
    this.profile,
    required this.onSignOut,
    required this.apis,
    required this.theme,
    required this.sidebar,
    required this.appInfo,
    this.creditUnionName = AppConfig.creditUnionName,
    this.showMapTiles = true,
  });

  final AuthSession session;

  /// The signed-in staff member's profile, for their branch.
  final ProfileController? profile;
  final VoidCallback onSignOut;
  final Apis apis;
  final ThemeController theme;
  final SidebarController sidebar;
  final AppInfo appInfo;

  /// Printed at the top of receipts.
  final String creditUnionName;

  /// Off in tests, so the Collectors map downloads no tiles.
  final bool showMapTiles;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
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

  bool get _isAdministrator =>
      widget.session.role == StaffRole.administrator;

  List<AppSection> get _sections => AppSection.visibleTo(widget.session.role);

  String? get _branchName => widget.profile?.branchName;

  /// Agents' branch, for the "… branch only" chip on pages the backend
  /// limits to it (option B2). Null for Administrators, who see every
  /// branch, and until the profile is read.
  String? get _scopeBranch => _isAdministrator ? null : _branchName;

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
            approvalApi: widget.apis.approvals,
            loanApi: widget.apis.loans,
            reportApi: widget.apis.reports,
            isAdministrator: _isAdministrator,
          ),
        AppSection.reports => ReportsPage(
            api: widget.apis.reports,
            branchApi: widget.apis.branches,
            isAdministrator: _isAdministrator,
            scopeBranch: _scopeBranch,
          ),
        AppSection.loans => LoansPage(
            api: widget.apis.loans,
            memberApi: widget.apis.members,
            isAdministrator: _isAdministrator,
            scopeBranch: _scopeBranch,
          ),
        AppSection.approvals => ApprovalsPage(
            key: ValueKey('approvals-$_approvalsTab'),
            api: widget.apis.approvals,
            isAdministrator: _isAdministrator,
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
            isAdministrator: _isAdministrator,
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
        AppSection.settings => SettingsScreen(
            session: widget.session,
            branchName: _branchName,
            onSignOut: widget.onSignOut,
            theme: widget.theme,
            sidebar: widget.sidebar,
            appInfo: widget.appInfo,
          ),
        _ => SectionPlaceholder(
            key: Key('page.${section.name}'),
            section: section,
          ),
      };
}
