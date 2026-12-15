import 'package:flutter/material.dart';

import '../approvals/review_queue.dart';
import '../members/member_api.dart';
import 'loan_api.dart';
import 'loan_application_pane_state.dart';

/// One application: what was asked for, what it costs, the guarantors and,
/// for Administrators while it waits, Approve (with the payout confirmed)
/// and Reject.
class LoanApplicationPane extends StatefulWidget {
  const LoanApplicationPane({
    super.key,
    required this.api,
    required this.memberApi,
    required this.application,
    required this.product,
    required this.isAdministrator,
    required this.onReviewed,
  });

  final LoanApi api;
  final MemberApi memberApi;
  final LoanApplicationRecord application;
  final LoanProduct? product;
  final bool isAdministrator;
  final OnReviewed onReviewed;

  @override
  State<LoanApplicationPane> createState() => LoanApplicationPaneState();
}
