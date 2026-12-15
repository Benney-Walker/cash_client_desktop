import 'package:flutter/material.dart';

import '../approvals/approval_api.dart';
import '../branches/branch_api.dart';
import '../reports/report_api.dart';
import '../common/gradient_button.dart';
import '../common/page_title.dart';
import 'kyc_image_picker.dart';
import 'member_api.dart';
import 'member_details_pane.dart';
import 'member_search_pane.dart';
import 'register_member_flow.dart';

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
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  bool _registering = false;
  String? _selectedId;

  static const double _panelWidth = 440;

  @override
  Widget build(BuildContext context) {
    if (_registering) {
      return RegisterMemberFlow(
        api: widget.api,
        branchApi: widget.branchApi,
        pickImage: widget.pickImage,
        acceptDrops: widget.acceptDrops,
        onClose: () => setState(() => _registering = false),
        onViewMember: (memberId) => setState(() {
          _registering = false;
          _selectedId = memberId;
        }),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final selected = _selectedId;

    return Padding(
      key: const Key('page.members'),
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: PageTitle('Members')),
              GradientButton(
                key: const Key('members.register'),
                onPressed: () => setState(() => _registering = true),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 8),
                    Text('Register member'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: MemberSearchPane(
                    api: widget.api,
                    selectedId: selected,
                    onSelect: (id) => setState(() => _selectedId = id),
                  ),
                ),
                if (selected != null) ...[
                  const SizedBox(width: 24),
                  Container(
                    width: _panelWidth,
                    padding: const EdgeInsets.only(left: 24),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                    child: MemberDetailsPane(
                      key: ValueKey(selected),
                      api: widget.api,
                      memberId: selected,
                      approvalApi: widget.approvalApi,
                      reportApi: widget.reportApi,
                      isAdministrator: widget.isAdministrator,
                      pickImage: widget.pickImage,
                      acceptDrops: widget.acceptDrops,
                      onClose: () => setState(() => _selectedId = null),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
