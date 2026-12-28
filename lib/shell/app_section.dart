import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import 'app_section_group.dart';

/// The sections in the sidebar, top to bottom, in their groups (chosen
/// design 05 C, owner decision 14 December 2026): Daily work, Lending,
/// Office, then Settings on its own at the bottom.
///
/// Both roles see every section except those marked [managersOnly]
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
  // Agents see it too since 24 December 2026, with the ID documents tab
  // only (banking backend PR #35; owner decision).
  approvals(
    'Approvals',
    Icons.verified_user_outlined,
    Icons.verified_user,
    AppSectionGroup.office,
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
    managersOnly: true,
  ),
  // The withdrawal fee, limits and loan products (owner decisions
  // 28 December 2026).
  financialSettings(
    'Financial settings',
    Icons.tune_outlined,
    Icons.tune,
    AppSectionGroup.office,
    managersOnly: true,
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
    this.managersOnly = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// The sidebar group the section sits in.
  final AppSectionGroup group;

  /// Hidden from Agents: the backend keeps the section's endpoints to
  /// Managers. Owner decision 24 November 2026.
  final bool managersOnly;

  /// The sections [role] sees, in sidebar order. Presentation only: the
  /// backend checks the real roles on every request.
  static List<AppSection> visibleTo(StaffRole? role) => [
        for (final s in values)
          if (!s.managersOnly || role == StaffRole.manager) s,
      ];
}
