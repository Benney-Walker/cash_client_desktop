import 'package:flutter/material.dart';

import '../members/member_api.dart';
import 'approve_loan_dialog_state.dart';
import 'loan_api.dart';

/// Confirms an approval with the payout (owner decision: approving pays
/// money out, so it asks first). The amount can be lowered to the
/// product's minimum. Returns the amount to approve, or null.
class ApproveLoanDialog extends StatefulWidget {
  const ApproveLoanDialog({
    super.key,
    required this.application,
    required this.product,
    required this.memberApi,
  });

  final LoanApplicationRecord application;
  final LoanProduct? product;
  final MemberApi memberApi;

  @override
  State<ApproveLoanDialog> createState() => ApproveLoanDialogState();
}
