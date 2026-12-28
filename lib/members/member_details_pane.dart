import 'package:flutter/material.dart';

import '../approvals/approval_api.dart' show ApprovalApi;
import '../reports/report_api.dart';
import 'kyc_image_picker.dart';
import 'member_api.dart';
import 'member_details_pane_state.dart';

/// The details panel of the Members page (chosen design 07 B, without a
/// Loans section: loans are shown in Loans): one member's details,
/// accounts and ID document (`GET /api/v1/members/{id}/kyc`), with
/// "Upload ID document" when the signed-in staff member may upload: no
/// document yet, or a rejected one and they registered the member.
///
/// Contact details (phone, address, occupation): Managers edit them
/// directly; Agents send a change for a Manager to approve and see
/// their latest request's outcome here (owner decisions 24 November 2026).
///
/// Give it a key per member (`ValueKey(memberId)`) so it starts fresh when
/// another member is chosen.
class MemberDetailsPane extends StatefulWidget {
  const MemberDetailsPane({
    super.key,
    required this.api,
    required this.memberId,
    required this.staffId,
    this.approvalApi,
    this.reportApi,
    this.onClose,
    this.isManager = false,
    this.pickImage = pickKycImageFile,
    this.acceptDrops = true,
  });

  final MemberApi api;
  final String memberId;

  /// The signed-in staff member: a rejected ID document may be re-uploaded
  /// only by the staff member who registered the member.
  final String staffId;
  final ApprovalApi? approvalApi;

  /// For "Statement" beside each account; left out without it.
  final ReportApi? reportApi;

  /// Closes the details panel; the close button is left out without it.
  final VoidCallback? onClose;
  final bool isManager;
  final PickKycImage pickImage;
  final bool acceptDrops;

  @override
  State<MemberDetailsPane> createState() => MemberDetailsPaneState();
}
