import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import 'app_section_group.dart';

/// The sections in the sidebar, top to bottom, in their groups (chosen
/// design 05 C, owner decision 14 December 2026): Daily work, Lending,
/// Office, then Settings on its own at the bottom.
///
/// Both roles see every section except those marked [administratorsOnly]
/// (Phase 6, owner decisions 24 November 2026). The sidebar only affects
/// presentation; the backend decides what a staff member can actually see
/// and do.
enum AppSection {
  dashboard(
    'Dashboard',
    Icons.space_dashboard_outlined,
    Icons.space_dashboard,
    AppSectionGroup.dailyWork,
  ),
  members(
    'Members',
    Icons.people_outline,
    Icons.people,
    AppSectionGroup.dailyWork,
  ),
  transactions(
    'Transactions',
    Icons.payments_outlined,
    Icons.payments,
    AppSectionGroup.dailyWork,
  ),
  submissions(
    'Daily submissions',
    Icons.fact_check_outlined,
    Icons.fact_check,
    AppSectionGroup.dailyWork,
  ),
  collectors(
    'Collectors',
    Icons.place_outlined,
    Icons.place,
    AppSectionGroup.dailyWork,
  ),
  loans(
    'Loans',
    Icons.request_quote_outlined,
    Icons.request_quote,
    AppSectionGroup.lending,
  ),
  approvals(
    'Approvals',
    Icons.verified_user_outlined,
    Icons.verified_user,
    AppSectionGroup.office,
    administratorsOnly: true,
  ),
  reports(
    'Reports',
    Icons.insert_chart_outlined,
    Icons.insert_chart,
    AppSectionGroup.office,
  ),
  staff('Staff', Icons.badge_outlined, Icons.badge, AppSectionGroup.office),
  branches(
    'Branches',
    Icons.store_outlined,
    Icons.store,
    AppSectionGroup.office,
    administratorsOnly: true,
  ),
  settings(
    'Settings',
    Icons.settings_outlined,
    Icons.settings,
    AppSectionGroup.bottom,
  );

  const AppSection(
    this.label,
    this.icon,
    this.selectedIcon,
    this.group, {
    this.administratorsOnly = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// The sidebar group the section sits in.
  final AppSectionGroup group;

  /// Hidden from Agents: the backend keeps the section's endpoints to
  /// Administrators (`/api/admin/**`). Owner decision 24 November 2026.
  final bool administratorsOnly;

  /// The sections [role] sees, in sidebar order. Presentation only: the
  /// backend checks the real roles on every request.
  static List<AppSection> visibleTo(StaffRole? role) => [
        for (final s in values)
          if (!s.administratorsOnly || role == StaffRole.administrator) s,
      ];
}
