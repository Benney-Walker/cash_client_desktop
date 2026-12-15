import 'package:flutter/material.dart';

import '../approvals/approval_api.dart';
import '../branches/branch_api.dart';
import '../reports/report_api.dart';
import 'kyc_image_picker.dart';
import 'member_api.dart';
import 'members_page_state.dart';

/// The Members section (chosen design 07 B): find a member and pick them
/// from a table; their details open in a panel on the right, with a close
/// button. "Register member" is at the top. Administrators
/// and agents both use it; what each may see is decided by the backend
/// (CASH_CLIENT_DESKTOP.md section 18).
class MembersPage extends StatefulWidget {
  const MembersPage({
    super.key,
    required this.api,
    required this.branchApi,
    this.approvalApi,
    this.reportApi,
    this.isAdministrator = false,
    this.pickImage = pickKycImageFile,
    this.acceptDrops = true,
  });

  final MemberApi api;
  final BranchApi branchApi;

  /// For Administrators, to say when a member has a change waiting in
  /// Approvals.
  final ApprovalApi? approvalApi;

  /// For "Statement" beside each of a member's accounts.
  final ReportApi? reportApi;

  /// Administrators edit contact details directly; Agents send a request
  /// (owner decision 24 November 2026).
  final bool isAdministrator;

  /// Replaced in tests, with [acceptDrops] off (no drag-and-drop plugin
  /// there).
  final PickKycImage pickImage;
  final bool acceptDrops;

  @override
  State<MembersPage> createState() => MembersPageState();
}
