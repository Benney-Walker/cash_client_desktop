import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../branches/branch_api.dart';
import 'staff_api.dart';
import 'staff_page_state.dart';

/// The Staff section (chosen design 16 C): search and filters across the
/// top, the staff as cards grouped by role, the chosen staff member's
/// details and actions in a 400 px panel on the right, and "Add staff" at
/// the top for Administrators.
///
/// Administrators can edit, change roles, deactivate, reactivate, unlock
/// and release a collector's phone. Agents see their own branch's staff
/// (the backend's list) and can only release their collectors' phones.
/// This is presentation: the backend should refuse the rest for Agents too
/// (asked in CASH_CLIENT_DESKTOP.md section 14).
class StaffPage extends StatefulWidget {
  const StaffPage({
    super.key,
    required this.session,
    required this.api,
    required this.branchApi,
    this.scopeBranch,
  });

  final AuthSession session;
  final StaffApi api;
  final BranchApi branchApi;

  /// An Agent's branch: the backend lists only its staff, so the title says
  /// so (option B2).
  final String? scopeBranch;

  @override
  State<StaffPage> createState() => StaffPageState();
}
