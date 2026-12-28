import 'package:flutter/material.dart';

import '../approvals/approval_api.dart';
import '../branches/branch_api.dart';
import '../reports/report_api.dart';
import 'kyc_image_picker.dart';
import 'member_api.dart';
import 'members_page_state.dart';

/// The Members section (chosen design 07 B): the members listed newest
/// first, a search, and for Managers a branch dropdown (28 December 2026);
/// picking a member opens their details in a panel on the right, with a
/// close button. "Register member" is at the top. Managers
/// and agents both use it; what each may see is decided by the backend
/// (CASH_CLIENT_DESKTOP.md section 18).
class MembersPage extends StatefulWidget {
  const MembersPage({
    super.key,
    required this.api,
    required this.branchApi,
    required this.staffId,
    this.approvalApi,
    this.reportApi,
    this.isManager = false,
    this.scopeBranch,
    this.pickImage = pickKycImageFile,
    this.acceptDrops = true,
  });

  final MemberApi api;
  final BranchApi branchApi;

  /// The signed-in staff member, for who may re-upload a rejected ID.
  final String staffId;

  /// An Agent's branch, shown beside the title: their member list is that
  /// branch.
  final String? scopeBranch;

  /// For Managers, to say when a member has a change waiting in
  /// Approvals.
  final ApprovalApi? approvalApi;

  /// For "Statement" beside each of a member's accounts.
  final ReportApi? reportApi;

  /// Managers edit contact details directly; Agents send a request
  /// (owner decision 24 November 2026).
  final bool isManager;

  /// Replaced in tests, with [acceptDrops] off (no drag-and-drop plugin
  /// there).
  final PickKycImage pickImage;
  final bool acceptDrops;

  @override
  State<MembersPage> createState() => MembersPageState();
}
