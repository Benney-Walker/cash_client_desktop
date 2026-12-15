import 'package:flutter/material.dart';

import '../members/member_api.dart';
import 'loan_api.dart';
import 'loan_application_flow_state.dart';
import 'picked_member.dart';

export 'picked_member.dart';

/// Apply for a loan (steps, owner decision 24 November 2026): Member,
/// Product and amount, Guarantors and purpose, Review. Started from Loans
/// or from a member's details, which fills in the member.
///
/// Only active members can borrow and be guarantors (backend rules), so
/// the steps check that first; the backend still checks everything else
/// (membership length, one loan at a time) and its reason is shown.
class LoanApplicationFlow extends StatefulWidget {
  const LoanApplicationFlow({
    super.key,
    required this.api,
    required this.memberApi,
    required this.onClose,
    this.member,
    this.closeLabel = 'Loans',
  });

  final LoanApi api;
  final MemberApi memberApi;
  final VoidCallback onClose;

  /// Filled in when started from a member's details.
  final PickedMember? member;

  /// Where the breadcrumb leads back to.
  final String closeLabel;

  @override
  State<LoanApplicationFlow> createState() => LoanApplicationFlowState();
}
