import 'package:flutter/material.dart';

import '../common/detail_header.dart';
import '../common/step_flow.dart';
import 'loan_api.dart';
import 'loan_details_view.dart';
import 'loan_labels.dart';
import 'loan_pane.dart';

/// The state of [LoanPane]: loads the loan.
class LoanPaneState extends State<LoanPane> {
  LoanDetails? _loan;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final loan = await widget.api.loan(widget.loanId);
      if (mounted) setState(() => _loan = loan);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loan = _loan;
    final error = _error;
    if (loan != null) {
      return ListView(
        key: const Key('loan.pane'),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          DetailHeader(
            title: loan.memberName,
            trailing: loanStatusPill(loan),
          ),
          const SizedBox(height: 16),
          LoanDetailsView(loan: loan),
        ],
      );
    }
    if (error != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: ErrorBanner(
          key: const Key('loan.error'),
          message: loanErrorMessage(error),
          actionLabel: 'Try again',
          onAction: _load,
        ),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}
